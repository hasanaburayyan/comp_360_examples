## 🖥️ On Manager Node (Ubuntu)
wget https://apt.puppet.com/puppet7-release-focal.deb
sudo dpkg -i puppet7-release-focal.deb
sudo apt update
sudo apt install puppetserver -y

sudo systemctl start puppetserver

## 🖥️ On Agent Nodes (Ubuntu)
wget https://apt.puppet.com/puppet7-release-focal.deb
sudo dpkg -i puppet7-release-focal.deb
sudo apt update
sudo apt install puppet-agent -y

# Set the Puppet Server (use the manager's PRIVATE DNS name)
sudo /opt/puppetlabs/bin/puppet config set server ip-10-0-1-164.ec2.internal --section main

# Trigger cert request
sudo /opt/puppetlabs/bin/puppet agent --test


## 🔐 Back on Manager Node
# Get private DNS name (used in certs)
hostname -f

# Set certname + server in puppet.conf
sudo nano /etc/puppetlabs/puppet/puppet.conf

# Add under [main]
[main]
certname = ip-10-0-1-120.ec2.internal
server = ip-10-0-1-120.ec2.internal

# Restart Puppet Server
sudo systemctl restart puppetserver

# List and sign certificates
sudo /opt/puppetlabs/bin/puppetserver ca list
sudo /opt/puppetlabs/bin/puppetserver ca sign --all

## 📝 Define the Manifest (On Manager)
sudo nano /etc/puppetlabs/code/environments/production/manifests/site.pp
node default {
  package { 'nginx':
    ensure => installed,
  }

  service { 'nginx':
    ensure => running,
    enable => true,
  }
}


## 🔁 Back on Agent Nodes
# Trigger the agent to pull the manifest and apply it
sudo /opt/puppetlabs/bin/puppet agent --test

## ✅ Confirm NGINX
curl http://localhost
