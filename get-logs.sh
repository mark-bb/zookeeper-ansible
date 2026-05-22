alias pssh='/home/mbarinstein/pssh/.venv/bin/pssh'
DIR="$(cd "$(dirname $0)" && pwd -P)"
pssh -i -h ${DIR?}/machines.txt -- sh -c \"tail -50 /opt/zookeeper/logs/zookeeper-zookeeper-server-*.out\"

