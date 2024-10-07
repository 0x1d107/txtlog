#!/bin/bash
find posts -type l | xargs -rn 1 bash bin/del-post.sh
touch README
