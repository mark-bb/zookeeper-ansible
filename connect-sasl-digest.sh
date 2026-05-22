e=$(sed '1q;d' machines.txt)
h=${e#*@}

keystore=~/certs/$(hostname -s).pem
truststore=~/certs/truststore.pem

export CLIENT_JVMFLAGS="
-Djava.security.auth.login.config=${PWD}/zk_jaas_ch.conf
-Dzookeeper.clientCnxnSocket=org.apache.zookeeper.ClientCnxnSocketNetty
-Dzookeeper.client.secure=true
-Dzookeeper.ssl.keyStore.location=${keystore?}
-Dzookeeper.ssl.keyStore.type=PEM
-Dzookeeper.ssl.trustStore.location=${truststore?}
-Dzookeeper.ssl.trustStore.type=PEM
"

/opt/zookeeper/bin/zkCli.sh -server ${h?}:2281 "$@"
