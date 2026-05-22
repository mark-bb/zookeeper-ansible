# Zookeeper [un]installing

With ssl & digest support


## Notes
- The only playbok at the moment is `zookeeper.yml` 
- Java must be installed separately on Zookeeper hosts. `java` executable must be in the system path.  
Seems, that `JAVA_HOME` can be specified in the `roles/zookeeper/templates/zookeeper-env.sh.j2`
- Distributions & certs must be placed to the `roles/zookeeper/files/` directory. Its current contents is:
```
tree roles/zookeeper/files
roles/zookeeper/files
├── cert
│   ├── hdfs-01.vm.stsoft.lan.pem
│   ├── hdfs-02.vm.stsoft.lan.pem
│   ├── hdfs-03.vm.stsoft.lan.pem
│   └── truststore.pem
└── distrib
    └── apache-zookeeper-3.7.2-bin.tar.gz -> /distrib/zookeeper/apache-zookeeper-3.7.2-bin.tar.gz
```
One may find the zookeeper distribution in the `10.0.100.149:/distrib/zookeeper/` nfs directory, for example.
- Certificates generation  
  - Node cert & key file in the PEM format must have the `<inventory_hostname>.pem` name  
  - `truststore.pem` may contain a single root CA cert or root CA & intermediate CA certs
  - One may find the corresponding scripts for cert generation in the `10.0.100.149:/distrib/cert/` nfs directory, for example.  
  the `gen_certs_from_file.sh` script there uses root or intermediate cert & key for certificate creation for each fqdn hostname in the input file provided to the script. The `truststore.pem` file there already contains root & intermediate certs inside (`root-ca.crt` & `intermediate-ca.crt`). These `root-ca.{crt,key}` and `intermediate-ca.{crt,key}` files can be used immediately to sign node certs with `gen_certs_from_file.sh` without need to generate them again.

## Commands examples
- Installing / reconfiguring
```
ansible-playbook zookeeper.yml
```
- Stopping
```
ansible-playbook zookeeper.yml -e 'play_action=stop'
```
- Starting
```
ansible-playbook zookeeper.yml -e 'play_action=start'
```

## Useful commands  
- Configs on the 1-st ZK node of the inventory
```
ansible -m shell -a "ls -l /opt/zookeeper/cert" $(grep -A1 -F [zookeepers inv | tail -1)
ansible -m shell -a "cat /opt/zookeeper/conf/zoo.cfg" $(grep -A1 -F [zookeepers inv | tail -1)
ansible -m shell -a "cat /opt/zookeeper/conf/zookeeper-env.sh" $(grep -A1 -F [zookeepers inv | tail -1)
```
- Zookeeper processes
```
ansible -m shell -a "ps -u zookeeper -o args= | grep 'zoo\.cfg$'" all
ansible -m shell -a "ps -fwwp \$(cat /home/zookeeper/data/zookeeper_server.pid)" all
```
- Log files  
On the 3-rd ZK node of the inventory
```
ansible -m shell -a "sh -c 'tail -100 \$(ls -tr /opt/zookeeper/logs/zookeeper-zookeeper-server-*.out | tail -1)'"  $(grep -A3 -F [zookeepers inv | tail -1)
```
- Connection & status
```
cert=/distrib/cert/certs/hdfs-01-03/zk/hdfs-03.crt
key=/distrib/cert/certs/hdfs-01-03/zk/hdfs-03.key
cafile=roles/zookeeper/files/cert/truststore.pem

openssl s_client -connect hdfs-01.vm.stsoft.lan:2281 \
-cert ${cert?} \
-key ${key?} \
-CAfile ${cafile?} \
-state -quiet

echo "stat" | nc --ssl --ssl-cert ${cert?} --ssl-key ${key?} hdfs-01.vm.stsoft.lan 2281
```
- ACL  
The `/clickhouse` node can be created for Clickhouse.  
Suppose it has username `ch` and password `chsecret`. We compute the corresponding digest (can be computed with JAVA as well as playbook does it):
```
echo -n ch:chsecret | openssl dgst -binary -sha1 | openssl base64
E/Elk/liGnzgGqtkPXslt5B5a6s=
```
and use as follows (superuser's username and password are specified via playbook parameters, see `zk_superDigest`):
```
/opt/zookeeper/bin/zkCli.sh -server hdfs-01.vm.stsoft.lan:2281
addauth digest super:adminsecret
create /clickhouse
setAcl -R /clickhouse digest:ch:E/Elk/liGnzgGqtkPXslt5B5a6s=:crdwa
close
```

Now the `ch` user can connect and list this node:
```
/opt/zookeeper/bin/zkCli.sh -server hdfs-01.vm.stsoft.lan:2281
addauth digest ch:chsecret
ls /clickhouse
```
- zkCli.sh
```
export CLIENT_JVMFLAGS="
-Dzookeeper.clientCnxnSocket=org.apache.zookeeper.ClientCnxnSocketNetty
-Dzookeeper.client.secure=true
-Dzookeeper.ssl.keyStore.location=${PWD}/roles/zookeeper/files/cert/hdfs-01.vm.stsoft.lan.pem
-Dzookeeper.ssl.keyStore.type=PEM
-Dzookeeper.ssl.trustStore.location=${PWD}/roles/zookeeper/files/cert/truststore.pem
-Dzookeeper.ssl.trustStore.type=PEM
"

/opt/zookeeper/bin/zkCli.sh -server hdfs-01.vm.stsoft.lan:2281 whoami
Auth scheme: User
x509: CN=hdfs-01
ip: 10.0.100.149
2024-07-24 13:31:58,350 [myid:] - INFO  [main:o.a.z.u.ServiceUtils@45] - Exiting JVM with code 0

/opt/zookeeper/bin/zkCli.sh -server hdfs-01.vm.stsoft.lan:2281
addauth digest ch:chsecret
[zk: hdfs-01.vm.stsoft.lan:2281(CONNECTED) 1] ls /clickhouse
[]
[zk: hdfs-01.vm.stsoft.lan:2281(CONNECTED) 2] getAcl /clickhouse
'digest,'ch:E/Elk/liGnzgGqtkPXslt5B5a6s=
: cdrwa
```

## Uninstalling
**TBD**  
