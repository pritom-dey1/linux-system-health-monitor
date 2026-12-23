#!/bin/bash

show_header(){
	echo "==================================="
	 echo "LINUX SYSTEM HEALTH MONITOR"
	echo "=================================="
}
show_header


show_system_info(){
	echo "[ SYSTEM INFORMATION ]"
	echo "HOST NAME : $(hostname)"
	echo "OPERATNIG SYSTEM : $(grep 'PRETTY_NAME=' /etc/os-release | cut -d '=' -f 2 | tr -d '"')"
	echo "KERNEL VERSION $(uname -r)"
	echo "Architecture : $(uname -m)"	
	echo "SYSTEM UPDATE : $(uptime -p)"
}
show_system_info
