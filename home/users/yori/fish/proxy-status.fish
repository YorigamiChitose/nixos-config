if set -q http_proxy
  echo "proxy on: $http_proxy"
  echo "all_proxy: $all_proxy"
  echo "no_proxy: $no_proxy"
else
  echo "proxy off"
end
