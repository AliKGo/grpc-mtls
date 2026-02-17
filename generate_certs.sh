#!/bin/bash
set -e

mkdir -p certs/ca certs/server certs/clients

#####################################
#            CA
#####################################

echo "### Generating CA ###"

openssl genrsa -out certs/ca/ca.key 4096

cat > certs/ca/ca_cert.cnf <<EOL
[ req ]
default_bits       = 4096
prompt             = no
default_md         = sha256
distinguished_name = dn
x509_extensions    = v3_ca

[ dn ]
C  = KZ
ST = Astana
L  = Astana
O  = MyCompany
OU = CA
CN = MyCompany-CA

[ v3_ca ]
subjectKeyIdentifier=hash
authorityKeyIdentifier=keyid:always,issuer
basicConstraints = critical, CA:true
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
EOL

openssl req -x509 -new -nodes \
  -key certs/ca/ca.key \
  -sha256 -days 3650 \
  -out certs/ca/ca.crt \
  -config certs/ca/ca_cert.cnf


#####################################
#         SERVER CERT
#####################################

echo "### Generating Server Cert ###"

openssl genrsa -out certs/server/server.key 4096

cat > certs/server/server_cert.cnf <<EOL
[ req ]
default_bits       = 4096
prompt             = no
default_md         = sha256
distinguished_name = dn
req_extensions     = req_ext

[ dn ]
C  = KZ
ST = Astana
L  = Astana
O  = MyCompany
OU = Backend
CN = main-server.example.com

[ req_ext ]
subjectAltName = @alt_names
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth

[ alt_names ]
DNS.1 = main-server.example.com
IP.1  = 10.0.0.1
EOL


openssl req -new \
  -key certs/server/server.key \
  -out certs/server/server.csr \
  -config certs/server/server_cert.cnf

openssl x509 -req \
  -in certs/server/server.csr \
  -CA certs/ca/ca.crt \
  -CAkey certs/ca/ca.key \
  -CAcreateserial \
  -out certs/server/server.crt \
  -days 365 \
  -sha256 \
  -extensions req_ext \
  -extfile certs/server/server_cert.cnf


#####################################
#         CLIENT CERTS
#####################################

echo "### Generating Client Certs ###"

for client in client-almaty client-shymkent client-karaganda; do
  echo "Generating $client..."

  openssl genrsa -out certs/clients/$client.key 4096

cat > certs/clients/$client.cnf <<EOL
[ req ]
default_bits       = 4096
prompt             = no
default_md         = sha256
distinguished_name = dn
req_extensions     = req_ext

[ dn ]
C  = KZ
ST = Kazakhstan
L  = City
O  = MyCompany
OU = Clients
CN = $client

[ req_ext ]
keyUsage = critical, digitalSignature
extendedKeyUsage = clientAuth
EOL


  openssl req -new \
    -key certs/clients/$client.key \
    -out certs/clients/$client.csr \
    -config certs/clients/$client.cnf

  openssl x509 -req \
    -in certs/clients/$client.csr \
    -CA certs/ca/ca.crt \
    -CAkey certs/ca/ca.key \
    -CAcreateserial \
    -out certs/clients/$client.crt \
    -days 365 \
    -sha256
done

echo ""
echo "✅ All certificates generated successfully in certs/ folder."
