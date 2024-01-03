#!/bin/bash
find posts -type f -links +1 | xargs -rn 1 bash bin/del-post.sh
touch README
