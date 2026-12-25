set -gx http_proxy http://127.0.0.1:7890
set -gx https_proxy $http_proxy
set -gx all_proxy socks5://127.0.0.1:7890
set -gx no_proxy localhost,127.0.0.1,::1,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,169.254.0.0/16,.local,.lan
echo "proxy on: $http_proxy"
