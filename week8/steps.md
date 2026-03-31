## On Manager Nodde
wget https://apt.puppet.com/puppet7-release-focal.deb
sudo dpkg -i puppet7-release-focal.deb
sudo apt update
sudo apt install puppetserver -y


## On Agent nodes:
wget https://apt.puppet.com/puppet7-release-focal.deb
sudo dpkg -i puppet7-release-focal.deb
sudo apt update
sudo apt install puppet-agent -y

### This address will need to change (the test command will give you expectations)
sudo /opt/puppetlabs/bin/puppet config set server ip-10-0-1-120.ec2.internal --section main

then...
sudo /opt/puppetlabs/bin/puppet agent --test


## Back on manager!
get private dns name with `hostname -f`

sudo nano /etc/puppetlabs/puppet/puppet.conf

add:
[main]
certname = ip-10-0-1-120.ec2.internal
server = ip-10-0-1-120.ec2.internal


sudo /opt/puppetlabs/bin/puppetserver ca list
sudo /opt/puppetlabs/bin/puppetserver ca sign --all

### Back to node
sudo /opt/puppetlabs/bin/puppet agent --test

### Check nginx
curl http://localhost
