echo "Starting teardown"
./teardown.sh

echo "Teardown completed!"
echo "Starting dozzle stack"
./runDozzleStack.sh
echo "Dozzle stack is up! happy dozzling :)"
