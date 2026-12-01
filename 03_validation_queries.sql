{\rtf1\ansi\ansicpg1252\cocoartf2822
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fswiss\fcharset0 Helvetica;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\paperw11900\paperh16840\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\pard\tx720\tx1440\tx2160\tx2880\tx3600\tx4320\tx5040\tx5760\tx6480\tx7200\tx7920\tx8640\pardirnatural\partightenfactor0

\f0\fs24 \cf0 -- Validate source shipment volume\
SELECT\
    COUNT(*) AS total_rows,\
    COUNT(DISTINCT shipment_id) AS unique_shipments,\
    MIN(shipment_id) AS first_id,\
    MAX(shipment_id) AS last_id\
FROM dbo.shipments;\
\
\
-- Inspect shipment data\
SELECT TOP 10 *\
FROM dbo.shipments\
ORDER BY shipment_id;\
\
\
-- Inspect metadata-driven batch configuration\
SELECT *\
FROM dbo.ShipmentsControlTable\
WHERE CopyEnable = 1\
ORDER BY TaskID;\
\
\
-- Validate incremental source tables\
SELECT\
    '2025' AS dataset,\
    COUNT(*) AS total_rows,\
    MIN(shipment_id) AS first_id,\
    MAX(shipment_id) AS last_id\
FROM dbo.shipments_2025\
\
UNION ALL\
\
SELECT\
    '2026',\
    COUNT(*),\
    MIN(shipment_id),\
    MAX(shipment_id)\
FROM dbo.shipments_2026;}