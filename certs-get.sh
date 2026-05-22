DIR="$(cd "$(dirname "$0")" | pwd -P)"
SRC_DIR=~/certs
TGT_DIR="${DIR}/roles/zookeeper/files/cert"
for item in $(grep -v '^#' machines.txt); do
        h=${item#*@}
	cat "${SRC_DIR}/${h?}.crt" "${SRC_DIR}/${h?}.key" > "${TGT_DIR}/${h?}.pem"
done
cat "${SRC_DIR}/root-ca.crt" > "${TGT_DIR}/truststore.pem"
