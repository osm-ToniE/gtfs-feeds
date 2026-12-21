#!/bin/bash

#
# retrieve release date of latest GTFS feed in form "YYYY-MM-DD"
#

RELEASE_URL=$(./get-release-url.sh)

if [ -n "$RELEASE_URL" ]
then
    CONTENT_DISPOSITION=$(curl --connect-timeout 30 -sI $RELEASE_URL                                     | \
                        grep -F -i 'content-disposition:'                                                  | \
                        sed -e 's/^content-disposition:.*filename="//i'                                    \
                            -e 's/.*\([0-9][0-9]\)-\([0-9][0-9]\)-\([0-9][0-9][0-9][0-9]\).*$/\3-\2-\1/')

    if [ -n "$CONTENT_DISPOSITION" ]
    then
        result=$(date -d "$CONTENT_DISPOSITION" '+%Y-%m-%d' 2> ./release_date_error.log)
        if [ "$(echo $result | grep -c '^20[0-9][0-9]-[01][0-9]-[0123][0-9]$')" == 1 ]
        then
            RELEASE_DATE=$result
        fi
    fi

    if [ -z "$RELEASE_DATE" ]
    then
        mkdir tempdir

        wget -q -O tempdir/gtfs.zip $RELEASE_URL

        if [ -f tempdir/gtfs.zip -a -s tempdir/gtfs.zip ]
        then
            result=$(unzip -l tempdir/gtfs.zip | awk '/20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]/ { print $2; }' | sort -u | tail -1)
            if [ "$(echo $result | grep -c '^20[0-9][0-9]-[01][0-9]-[0123][0-9]$')" == 1 ]
            then
                RELEASE_DATE=$result

                mv tempdir $RELEASE_DATE
            fi
        fi
    fi
fi

echo $RELEASE_DATE
