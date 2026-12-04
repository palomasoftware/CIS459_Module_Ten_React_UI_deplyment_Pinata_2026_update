
#!/bin/bash

set -euo pipefail

BUILD_DIR="build"

if [ -z "${PINATA_JWT:-}" ]; then
    echo "PINATA_JWT is not configured."
    exit 1
fi

if [ ! -f "$BUILD_DIR/index.html" ]; then
    echo "React build not found."
    exit 1
fi

FILES=()

while IFS= read -r -d '' file; do

    relative="${file#"$BUILD_DIR"/}"

    FILES+=(
        -F "file=@${file};filename=website/${relative}"
    )

done < <(find "$BUILD_DIR" -type f -print0)

echo "Uploading React application to Pinata..."

RESPONSE=$(curl --fail-with-body --silent --show-error \
    -X POST \
    "https://api.pinata.cloud/pinning/pinFileToIPFS" \
    -H "Authorization: Bearer $PINATA_JWT" \
    "${FILES[@]}" \
    -F 'pinataMetadata={"name":"React-DApp"}' \
    -F 'pinataOptions={"cidVersion":1}')

echo "$RESPONSE" | jq .

CID=$(echo "$RESPONSE" | jq -er '.IpfsHash')

echo ""
echo "Upload successful!"
echo "CID: $CID"
echo "Application URL:"
echo "https://ipfs.io/ipfs/$CID/"

