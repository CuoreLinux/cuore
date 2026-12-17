# MacBooks with an SPI keyboard need macbook12-spi-driver, which is only packaged
# from unpinned git sources, so Cuore doesn't install it yet (D109).
product_name="$(cat /sys/class/dmi/id/product_name 2>/dev/null)"
if [[ $product_name =~ MacBook[89],1|MacBook1[02],1|MacBookPro13,[123]|MacBookPro14,[123] ]]; then
  echo "This MacBook's built-in keyboard needs a driver Cuore doesn't provide yet; use an external keyboard."
fi
