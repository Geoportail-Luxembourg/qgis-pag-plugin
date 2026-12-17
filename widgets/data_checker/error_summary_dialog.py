# -*- coding: utf-8 -*-
"""
/***************************************************************************
 ErrorSummaryDialog
                                 A QGIS plugin
 Gestion de Plans d'Aménagement Général du Grand-Duché de Luxembourg
                             -------------------
        begin                : 2015-10-23
        git sha              : $Format:%H$
        copyright            : (C) 2015 by arx iT
        email                : info@arxit.com
 ***************************************************************************/

/***************************************************************************
 *                                                                         *
 *   This program is free software; you can redistribute it and/or modify  *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 ***************************************************************************/
"""

from builtins import str
from builtins import range
import os
import csv

from qgis.PyQt import QtGui, uic
from qgis.PyQt.QtWidgets import QDialog, QFileDialog, QMessageBox, QTableWidgetItem, QHeaderView
from qgis.PyQt.QtGui import QColor
from qgis.PyQt.QtCore import QCoreApplication

from qgis.core import *

from ... import main

FORM_CLASS, _ = uic.loadUiType(os.path.join(
    os.path.dirname(__file__), 'error_summary_dialog.ui'))


class ErrorSummaryDialog(QDialog, FORM_CLASS):
    def __init__(self, schema_errors, data_errors, parent=None):
        '''
        Constructor.
        '''

        self.schema_errors = schema_errors
        self.data_errors = list()
        for layer, errors in data_errors:
            for feature, field, message in errors:
                self.data_errors.append((layer, feature, field, message))

        super(ErrorSummaryDialog, self).__init__(parent)
        # Set up the user interface from Designer.
        # After setupUI you can access any designer object by doing
        # self.<objectname>, and you can use autoconnect slots - see
        # http://qt-project.org/doc/qt-4.8/designer-using-a-ui-file.html
        # #widgets-and-dialogs-with-auto-connect
        self.setupUi(self)

        self.tabSchemaErrors.setHorizontalHeaderLabels([
            QCoreApplication.translate('ErrorSummaryDialog', 'Layer'),
            QCoreApplication.translate('ErrorSummaryDialog', 'Field name'),
            QCoreApplication.translate('ErrorSummaryDialog', 'Error')
        ])
        self.tabSchemaErrors.setColumnWidth(0, 150)
        self.tabSchemaErrors.setColumnWidth(1, 150)

        self.tabDataErrors.setHorizontalHeaderLabels([
            QCoreApplication.translate('ErrorSummaryDialog', 'Layer'),
            QCoreApplication.translate('ErrorSummaryDialog', 'Feature ID'),
            QCoreApplication.translate('ErrorSummaryDialog', 'Field name'),
            QCoreApplication.translate('ErrorSummaryDialog', 'Error')
            ])
        self.tabDataErrors.setColumnWidth(0, 150)
        self.tabDataErrors.setColumnWidth(1, 60)
        self.tabDataErrors.setColumnWidth(2, 150)
        self.tabDataErrors.currentCellChanged.connect(self._tabDataErrorsCellChanged)
        self.tabDataErrors.cellDoubleClicked.connect(self._tabDataErrorsCellDblClicked)

        self._loadSchemaErrors()
        self._loadDataErrors()

    def _loadSchemaErrors(self):
        self.tabSchemaErrors.setRowCount(len(self.schema_errors))

        rowindex = 0

        for layer, field, message in self.schema_errors:
            self.tabSchemaErrors.setItem(rowindex,0,QTableWidgetItem(layer.name())) # Layer name
            self.tabSchemaErrors.setItem(rowindex,1,QTableWidgetItem(field.name if field is not None else '')) # Field name
            self.tabSchemaErrors.setItem(rowindex,2,QTableWidgetItem(message)) # Message

            rowindex +=  1

    def _loadDataErrors(self):
        self.tabDataErrors.setRowCount(len(self.data_errors))

        rowindex = 0

        for layer, feature, field, message in self.data_errors:
            self.tabDataErrors.setItem(rowindex,0,QTableWidgetItem(layer.name())) # Layer name
            self.tabDataErrors.setItem(rowindex,1,QTableWidgetItem(str(feature.id()))) # Feature id
            self.tabDataErrors.setItem(rowindex,2,QTableWidgetItem(field.name if field is not None else '')) # Field name
            self.tabDataErrors.setItem(rowindex,3,QTableWidgetItem(message)) # Message

            rowindex +=  1

    def _tabDataErrorsCellChanged(self, currentRow, currentColumn, previousRow, previousColumn):
        # Deselect
        layer, feature, field, message = self.data_errors[previousRow]
        #layer.setSelectedFeatures([])
        layer.selectByIds([])

        layer, feature, field, message = self.data_errors[currentRow]
        #layer.setSelectedFeatures([feature.id()])
        layer.selectByIds([feature.id()])
        main.qgis_interface.mapCanvas().zoomToSelected(layer)

    def _tabDataErrorsCellDblClicked(self, row, column):
        # Deselect
        layer, feature, field, message = self.data_errors[row]

        # Start editing session
        if not layer.isEditable():
            layer.startEditing()

        #main.qgis_interface.legendInterface().setCurrentLayer(layer)
        main.qgis_interface.setActiveLayer(layer)


        features = layer.getFeatures(QgsFeatureRequest(feature.id()))

        for feature in features:
            main.qgis_interface.openFeatureForm(layer, feature, showModal=False)

    def exportToCsv(self):
        # Select CSV file to export
        dialog = QFileDialog()
        dialog.setFileMode(QFileDialog.FileMode.AnyFile)
        dialog.setAcceptMode(QFileDialog.AcceptMode.AcceptSave)
        dialog.setNameFilter('CSV file (*.csv)')
        dialog.setWindowTitle(QCoreApplication.translate('ErrorSummaryDialog','Select the csv location'))
        dialog.setSizeGripEnabled(False)
        result = dialog.exec()

        if result == 0:
            return

        selected_files = dialog.selectedFiles()

        if len(selected_files)==0:
            return

        # CSV filename and directory
        csv_filename = selected_files[0]
        # Explicit encoding: QGIS 4 runs Python in UTF-8 mode (PYTHONUTF8=1), the BOM lets Excel detect it
        csvfile = open(csv_filename, 'w', encoding='utf-8-sig')
        csvwriter = csv.writer(csvfile, delimiter=';')

        # Header
        csvwriter.writerow(['Layer name', 'Feature ID', 'Field name', 'Message', 'Centroid X', 'Centroid Y'])

        # Iterate errors
        for rowindex in range(self.tabDataErrors.rowCount()):
            row = []

            # Feature info
            for colindex in range(4):
                row.append(self.tabDataErrors.item(rowindex, colindex).text())

            # Centroid
            layer, feature, field, message = self.data_errors[rowindex]
            if feature.geometry().isGeosValid():
                centroid = feature.geometry().centroid().asPoint()
                row.append(centroid.x())
                row.append(centroid.y())

            csvwriter.writerow(row)

        csvfile.close()

        # Success message
        main.qgis_interface.messageBar().clearWidgets()
        main.qgis_interface.messageBar().pushSuccess(QCoreApplication.translate('ErrorSummaryDialog','Success'),
                                                                   QCoreApplication.translate('ErrorSummaryDialog','CSV export was successful'))