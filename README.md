

# Prometheus scaping its own server, its port 9090

scrape_configs:
  # The job name is added as a label `job=<job_name>` to any timeseries scraped from this config.
  - job_name: "prometheus"

    # metrics_path defaults to '/metrics'
    # scheme defaults to 'http'.

    static_configs:
      - targets: ["prometheus.lithesh.shop:9090"]
        labels:
          name: Prometheus



* Note: if do any changes in Prometheus.yaml configuration, need to restart Prometheus server to apply its changes.

sudo systemctl restart prometheus

checking in Prometheus in browser:

up[1m]
up[2m]
memory

prometheus_http_requests_total

--> status-> configuration-> we can see our configuration.


# Creating Nodes and scaping them


  #Static discovery of nodes in prometheus        
  - job_name: "nodes"
    static_configs:
      - targets: ["node-1.lithesh.shop:9100"]
        labels:
          name: node-1
      - targets: ["node-2.lithesh.shop:9100"]
        labels:
          name: node-2

sudo systemctl restart node_exporter

How to see updating logs
less /var/log/messages

we see the changes server up 1 or down 0.

node_memory_MemAvailable_bytes

node_disk_read_time_seconds_total


Installing Grafana for best visualization of metrics

select code and query up

legend name: custom -> {{name}}


Importing existing open source dashboards.

What is purpose of Service Discovery?

For cloud environments, Prometheus should find the nodes automatically and add them to scape list.

Service Discovery:

Prometheus first describe  ec2 stances --> listing ec2 instances --> get the IP address
filter using tags, Monitoring --> true


  #Dynamic discovery of nodes in prometheus 
  - job_name: 'ec2-nodes'
    ec2_sd_configs:
      - region: us-east-1
        port: 9100
    relabel_configs:
      - source_labels: [__meta_ec2_instance_id]
        target_label: instance_id
      - source_labels: [__meta_ec2_private_ip]
        target_label: private_ip
      - source_labels: [__meta_ec2_tag_Name]
        target_label: instance_name
        regex: node-.*
        action: keep


# Note: Prometheus should have describe permission to do.  


* creating role for ec2 instance to describe ec2, and add a role for it. Role: PrometheusEC2Describe

Description: Allows Prometheus server to describe ec2 instances for dynamic scapping or ec2 service discovery.

Creating a policy EC2Describe for it and attach to Prometheus role.  Then attach the role to Prometheus Server.



# Alert Manager

setting up alerts for any resources changes.

instance down
cpu utilization or high utilization alert
disk utilization or high utilization alert
ram utilization or high utilization alert
network  utilization or high utilization alert


Prometheus raising alert, alert manager sends alert to relevant persons.

Amazon SES


# Alertmanager configuration
alerting:
  alertmanagers:
    - static_configs:
        - targets:
          - prometheus.lithesh.shop:9093

# Load rules once and periodically evaluate them according to the global 'evaluation_interval'.
rule_files:
  - "alert-rules/*.yaml"
  # - "second_rules.yml"


Work on slack alerts


# This is only Server or Node monitoring, not pod monitoring.
























# Login into prometheus server and run the below commands:
```
git clone https://github.com/rajalingarao/11.1.create_prometheus_server.git
```
```
sudo sh 11.1.create_prometheus_server/install/prometheus/prometheus.sh
```
```
sudo sh 11.1.create_prometheus_server/install/grafana/grafana.sh
```
```
sudo sh 11.1.create_prometheus_server/install/alertmanager/alertmanager.sh
```
Opening prometheus server using port 9000:
```
http://prometheus.lithesh.shop:9090
```
Opening Grafana port 3000, Grafana installed in prometheus server.
```
http://prometheus.lithesh.shop:3000
```

# Prometheus
![alt text](prometheus.svg)

* Prometheus architecture contains master and node components. 
* It basically follows pull model. 
* Server periodically connects to nodes and fetch the metrics. 
* Node Exporter component in the servers are responsible to collect metrics from underlying server.

First let's make the nodes ready with exporters. Let's create 2 EC2 instances of t3.micro.

You can find automation scripts in this repo.

# Prometheus
prometheus systemctl service
```
[Unit]
Description=Prometheus Server
Documentation=https://prometheus.io/docs/introduction/overview/
After=network-online.target

[Service]
Restart=on-failure
ExecStart=/opt/prometheus/prometheus --config.file=/opt/prometheus/prometheus.yml

[Install]
WantedBy=multi-user.target
```

node_exporter systemctl service

```
[Unit]
Description=Node Exporter
After=network-online.target

[Service]
Restart=on-failure
ExecStart=/opt/node_exporter/node_exporter

[Install]
WantedBy=multi-user.target
```

Alert Manager

```
[Unit]
Description=Alertmanager
Wants=network-online.target
After=network-online.target

[Service]
Type=simple
WorkingDirectory=/opt/alertmanager/
ExecStart=/opt/alertmanager/alertmanager --config.file=/opt/alertmanager/alertmanager.yml

[Install]
WantedBy=multi-user.target
```
**NOTE: Make sure you are in /home/ec2-user/prometheus directory to run the script**

## Node Exporter (Linux)

* First download the node exporter. Take the root access.
```
sudo su -
```
Move to opt directory.

```
cd /opt
```

Download Node exporter.

```
wget https://github.com/prometheus/node_exporter/releases/download/v1.8.2/node_exporter-1.8.2.linux-amd64.tar.gz
```

Extract

```
tar -xf https://github.com/prometheus/node_exporter/releases/download/v1.8.2/node_exporter-1.8.2.linux-amd64.tar.gz
```

Rename

```
mv node_exporter-1.8.2.linux-amd64 node_exporter
```

Create a systemctl service

```
vim /etc/systemd/system/node_experter.service
```

copy the below content

```
[Unit]
Description=Node Exporter
After=network-online.target

[Service]
Restart=on-failure
ExecStart=/opt/node_exporter/node_exporter

[Install]
WantedBy=multi-user.target
```

Reload the daemon

```
systemctl daemon-reload
```

Enable the service

```
systemctl enable node_exporter
```

Start the service
```
systemctl start node_exporter
```