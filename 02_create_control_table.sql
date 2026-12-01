{\rtf1\ansi\ansicpg1252\cocoartf2822
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fswiss\fcharset0 Helvetica;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\paperw11900\paperh16840\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\pard\tx720\tx1440\tx2160\tx2880\tx3600\tx4320\tx5040\tx5760\tx6480\tx7200\tx7920\tx8640\pardirnatural\partightenfactor0

\f0\fs24 \cf0 CREATE TABLE dbo.ShipmentsControlTable (\
    TaskID INT NOT NULL PRIMARY KEY,\
    SourceTableName VARCHAR(255) NOT NULL,\
    FilterQuery VARCHAR(1000) NOT NULL,\
    DestinationTable VARCHAR(255) NOT NULL,\
    CopyEnable BIT NOT NULL DEFAULT 1\
);\
\
INSERT INTO dbo.ShipmentsControlTable\
    (TaskID, SourceTableName, FilterQuery, DestinationTable, CopyEnable)\
VALUES\
(1, 'shipments',\
 'SELECT * FROM dbo.shipments WHERE shipment_id BETWEEN ''SHP0000001'' AND ''SHP0001250''',\
 'shipments', 1),\
\
(2, 'shipments',\
 'SELECT * FROM dbo.shipments WHERE shipment_id BETWEEN ''SHP0001251'' AND ''SHP0002500''',\
 'shipments', 1),\
\
(3, 'shipments',\
 'SELECT * FROM dbo.shipments WHERE shipment_id BETWEEN ''SHP0002501'' AND ''SHP0003750''',\
 'shipments', 1),\
\
(4, 'shipments',\
 'SELECT * FROM dbo.shipments WHERE shipment_id BETWEEN ''SHP0003751'' AND ''SHP0005000''',\
 'shipments', 1);}