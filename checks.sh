alias pssh='/home/mbarinstein/pssh/.venv/bin/pssh'
e=$(sed '1q;d' machines.txt)
h=${e#*@}

cert=~/certs/$(hostname -s).crt
key=~/certs/$(hostname -s).key
cafile=roles/zookeeper/files/cert/truststore.pem

#-state -quiet \
openssl s_client -connect ${h?}:2281 \
-cert ${cert?} \
-key ${key?} \
-CAfile ${cafile?} \
</dev/null

#echo nc --ssl --ssl-cert ${cert?} --ssl-key ${key?} ${h?} 2281
#echo "stat" | nc --ssl --ssl-cert ${cert?} --ssl-key ${key?} ${h?} 2281
# echo "stat" | nc --ssl --ssl-cert ${cert?} --ssl-key ${key?} --ssl-trustfile ${cafile?} ${h?} 2282
pssh -i -h machines.txt -- sh -c \"curl -s http://\$\(hostname\):8080/commands/stat \| jq -r \'.server_stats.server_state\'\"
