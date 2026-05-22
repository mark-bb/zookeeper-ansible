set -x
user=${1?"User name must be specified"}
DIR="$(cd "$(dirname "$0")" && pwd -P)"
e=$(sed '1q;d' "${DIR?}/machines.txt")
h=${e#*@}

storetype=jks
keystore=~/certs/${h?}.keystore.${storetype?}
truststore=~/certs/truststore.${storetype?}

password="passw0rd"
jaas_template=${DIR?}/zk_jaas_kerberos.conf
if printf "${user?}" | grep '/' &>/dev/null; then
   file=${user#*/}.${user%/*}
else
   file=${user}
fi

jaas_file=${DIR?}/zk_jaas_kerberos.conf.${file?}
sed \
-e "s|{{ user }}|${user?}|g" \
-e "s|{{ file }}|${file?}|g" \
${jaas_template?} > ${jaas_file}
shift

#-Dsun.security.krb5.debug=true
export CLIENT_JVMFLAGS="
-Djavax.security.auth.useSubjectCredsOnly=false
-Djava.security.auth.login.config=${jaas_file?}
-Dzookeeper.clientCnxnSocket=org.apache.zookeeper.ClientCnxnSocketNetty
-Dzookeeper.client.secure=true
-Dzookeeper.ssl.keyStore.location=${keystore?}
-Dzookeeper.ssl.keyStore.type=${storetype?}
-Dzookeeper.ssl.keyStore.password=${password?}
-Dzookeeper.ssl.trustStore.location=${truststore?}
-Dzookeeper.ssl.trustStore.type=${storetype?}
-Dzookeeper.ssl.trustStore.password=${password?}
"

/opt/zookeeper/bin/zkCli.sh -server ${h?}:2281 "$@"
