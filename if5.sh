#!/bin/bash
ABC=125
BCD=123
    if [ $ABC -ne 124 ]; then
        echo "true"
elif [ $ABC -eq 124 ]; then
        echo "second true"
else
        echo "false"
fi