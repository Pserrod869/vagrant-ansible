#!/usr/bin/env bash
set -e

echo "Comprobando que vsftpd está activo y escuchando solo en IPv4..."
ansible negocio -m command -a "ss -tlpn | grep vsftpd"

echo "Comprobando certificado TLS generado para pserrod869.test..."
ansible negocio -m command -a "openssl x509 -in /etc/ssl/pserrod869/pserrod869.test.crt -noout -subject -dates"