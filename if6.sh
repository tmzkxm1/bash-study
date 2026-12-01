#!/bin/bash
ABC=125
BCD=123

if [ $ABC -ne 124 ]; then
        echo "true"
        if [ $ABC -gt 124 ]; then
            echo "gt"
        fi
else
        echo "false"
fi