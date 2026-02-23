#!/bin/bash
echo "Waiting for apt-cacher-ng to launch on port 3142 ..."

MAX_ATTEMPTS=30
ATTEMPTS=0

while ! nc -z 10.0.1.20 3142; do
    ((ATTEMPTS++))
    if [ $ATTEMPTS -ge $MAX_ATTEMPTS ]; then
        echo "apt-cacher-ng service not available after $((ATTEMPTS * 8)) seconds. Exiting."
        exit 1
    fi

    sleep 8 # wait for 8 seconds before polling again
    echo "apt-cacher-ng not yet ready ..."
done

echo "apt-cacher-ng service ready"
exit 0