#!/bin/bash

cd /home/ec2-user

echo "*************Cloning repository..*************"
git clone https://github.com/rajalingarao/11.1.create_prometheus_server.git

cd 11.1.create_prometheus_server

echo "*************installing Prometheus - start*************"
sudo sh install/prometheus/prometheus.sh || exit 1
echo "************Prometheus - done**************************"

echo "*************Installing Grafana - start***********"
sudo sh install/grafana/grafana.sh || exit 1
echo "*************Grafana - done*************************"

echo "*************Installing Alertmanager - start************"
sudo sh install/alertmanager/alertmanager.sh || exit 1
echo "**************Alert manager - done****************"

echo "All installations completed successfully."

echo "******prometheus status - start*******"
sudo systemctl status prometheus
echo "******prometheus status - end*******"
sudo netstat -lntp
echo "**************************************"


echo "*********grafana status - start**********"
sudo systemctl status grafana-server
echo "*********grafana status - end**************"
sudo netstat -lntp
echo "**************************************"


echo "********alertmanager status - start**********"
sudo systemctl status alertmanager
echo "********alertmanager status - end***********"
sudo netstat -lntp
echo "**************************************"





# * Full Meaning
# sudo sh install/prometheus/prometheus.sh || exit 1
# Equivalent to:
# sudo sh install/prometheus/prometheus.sh
# if [ $? -ne 0 ]
# then
#    exit 1
# fi