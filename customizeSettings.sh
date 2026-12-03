echo "Customize Settings.php"
sed -i  -e  '/SITE\[\x27organ/s/= \x27.*;/= \x27SanCapWeather.com\x27;/' \
        -e  '/SITE\[\x27copyr/s/Your Weather Website/SanCapWeather.com/' \
        -e  '/SITE\[\x27location/s/Somewhere, SomeState, USA/Sanibel, Florida, USA/' \
        -e  '/SITE\[\x27email/s/mailto:somebody@somemail.org/jackkozik at email.com/' \
        -e  '/SITE\[\x27latitude/s/= \x27.*;/= \x2726.468666\x27;/' \
        -e  '/SITE\[\x27longitude/s/= \x27.*;/= \x27-82.159859\x27;/' \
        -e  '/SITE\[\x27cityname/s/Saratoga/Sanibel/' \
        -e  '/SITE\[\x27tz/s/Los_Angeles/New_York/' \
        -e  '/SITE\[\x27WXSIM/s/true/false/' \
        -e  '/SITE\[\x27noaazone/s/= \x27.*;/= \x27FLZ165\x27;/' \
        -e  '/SITE\[\x27noaaradar/s/= \x27.*;/= \x27TBW\x27;/' \
        -e  '/SITE\[\x27WUregion/s/= \x27.*;/= \x27sw\x27;/' \
        -e  '/SITE\[\x27WUsatellite/s/= \x27.*;/= \x27se\x27;/' \
        -e  '/SITE\[\x27GR3radar/s/= \x27.*;/= \x27tbw\x27;/' \
        -e   '/SITE\[\x27fcsturlNWS/s@= \x27.*;@= \x27https://forecast\.weather\.gov/MapClick\.php?lat=26\.439800\&lon=-82\.071900\&unit=0\&lg=english\&FcstType=text\&TextType=2\x27;@' \
        Settings.php


sed -i  '/SITE\[\x27NWSforecasts/,/^);/ c\
$SITE[\x27NWSforecasts\x27]   = array( // for the advforecast2.php V3.xx version script \
// use "Zone|Location|Point-printableURL",  as entries .. first one will be the default forecast. \
"FLZ165|Coastal Lee|https://forecast.weather.gov/MapClick.php?lat=26.4398&lon=-82.0718&unit=0&lg=english&FcstType=text&TextType=2", \
);\
' Settings.php

sed -i '/SITE\[\x27NWSalertsCodes\x27/,/^);/ c\
$SITE[\x27NWSalertsCodes\x27] = array( \
"Coastal Lee|FLZ165|FLC071",\
);\
' Settings.php


echo "Customize Settings-weather.php"
sed -i  -e  '/SITE\[\x27clientrawfile/s/clientraw.txt/mount\/clientraw.txt/' \
        -e  '/SITE\[\x27WXtags/s/WEEWXtags.php/mount\/WEEWXtags.php/' \
        -e  '/SITE\[\x27graphImageDir/s/\.\//.\/mount\//' \
        -e  '/SITE\[\x27NOAAdir/s/\.\/NOAA\//.\/mount\/NOAA\//' \
        -e  '/SITE\[\x27conditionsMETAR/s/= \x27.*;/= \x27KFMY\x27;/' \
        -e  '/SITE\[\x27UV/s/true/false/' \
        -e  '/SITE\[\x27SOLAR/s/true/false/' \
        Settings-weather.php
# WEEWXtags.php $date is day/month/year ($datefmt = 'd/m/y')
grep -q 'WDdateMDY' Settings-weather.php || \
  sed -i '/SITE\[\x27WXtags/a\$SITE[\x27WDdateMDY\x27] = false; // WEEWXtags.php dates are d/m/y' Settings-weather.php

echo "Customize include-wxstatus.php: WeeWX clientraw.txt updates every 5 min archive, not realtime"
sed -i '/WXsoftware.. == .WEEWX. and isset(\$SITE\[.clientrawfile/,+1s/\$SITE\[\x27clientrawfile\x27\],60+30,/$SITE[\x27clientrawfile\x27],60*5+15,/' include-wxstatus.php

echo "Customize include-wxstatus.php: WeeWX NOAA report age limit 24h+15m (same as Cumulus)"
# WeeWX rebuilds NOAA-YYYY-MM.txt every archive cycle, but its FTP uploader skips files whose
# contents haven't changed. The file only changes when a daily summary number changes, so its
# age on the server is often 20-60+ min. It changes at least daily (new day line after midnight).
sed -i 's/\$SITE\[\x27NOAAdir\x27\]\.\$WEEWXnoaaFile,60\*5+15,/$SITE[\x27NOAAdir\x27].$WEEWXnoaaFile,24*60*60+15*60,/' include-wxstatus.php
# The "weather data" row checks the record time inside WEEWXtags.php, not the file time. WeeWX
# uploads ~20 s after each 5-min record, so just before the next upload it is ~5:22 old.
# Allow one missed cycle; real outages are still caught by the clientraw.txt check.
sed -i 's/langtransstr("weather data"),strtotime(\$chkdate),60\*5+15,/langtransstr("weather data"),strtotime($chkdate),60*10+15,/' include-wxstatus.php

echo "Customize check-fetch-times.php: strip :port from HTTP_HOST before gethostbyaddr()"
grep -q "preg_replace('/:\\\\d+\$/'" check-fetch-times.php || \
  sed -i "/\$ourIP = gethostbyname(\$ourHost);/i\\\\t\t\$ourHost = preg_replace('/:\\\\d+\$/','',\$ourHost);" check-fetch-times.php

echo "Customize ajaxWEEWXwx.js"
sed -i '/^var clientrawFile = \x27/s/clientraw.txt/.\/mount\/clientraw.txt/' ajaxWEEWXwx.js

#echo "Customize ajaxCUwx.js"
#sed -i '/realtimeFile = \x27/s/realtime.txt/.\/mount\/cumulus\/realtime.txt/' ajaxCUwx.js

echo "Customize wxquake.php"
sed -i -e '/$setLatitude/s//#&/' \
       -e '/$setLongitude/s//#&/' \
       -e '/$setLocationName/s//#&/' \
       -e '/$setTimeZone/s//#&/' \
       wxquake.php

echo "Customize wxmetar.php"
sed -i '/MetarList = array/,/^);/ c\
$MetarList = array ( // set this list to your local METARs \
  // Metar(ICAO) | Name of station | dist-mi | dist-km | direction | \
  "KFMY|Fort Myers, Florida, USA|20|32|ENE|", // lat=26.5833,long=-81.8667, elev=4, dated=03-SEP-20 \
  "KRSW|Fort Myers, Florida, USA|26|41|E|", // lat=26.5333,long=-81.7500, elev=10, dated=03-SEP-20 \
  "KPGD|Punta Gorda, Florida, USA|32|52|NNE|", // lat=26.9167,long=-82.0000, elev=7, dated=03-SEP-20 \
  "KAPF|Naples Municipal, Florida, USA|33|53|SE|", // lat=26.1500,long=-81.7667, elev=3, dated=03-SEP-20 \
  "KMKY|Marco Island, Florida, USA|45|72|SE|", // lat=26.0000,long=-81.6667, elev=2, dated=03-SEP-20 \
  "KVNC|Venice, Florida, USA|45|72|NNW|", // lat=27.0667,long=-82.4333, elev=6, dated=03-SEP-20 \
  "KIMM|Immokalee, Florida, USA|47|76|E|", // lat=26.4333,long=-81.4000, elev=12, dated=03-SEP-20 \
// list generated Sat, 02-May-2020 11:10am PDT at https://saratoga-weather.org/wxtemplates/find-metar.php \
);\
' wxmetar.php

echo "Customize menubar.php"
sed -i '/External Links/, /^<.ul>/ c\
<p class="sideBarTitle"><?php langtrans(\x27External Links\x27); ?></p>\
<ul>\
   <li><a href="https://ambientweather.net/dashboard/6fbc376946ad75893d451dbdbbeb017f" title="Ambient Weather">Ambient Weather </a></li>\
   <li><a href="http://www.wunderground.com/" title="Weather Underground">Weather Underground</a></li>\
   <li><a href="https://www.wunderground.com/personal-weather-station/dashboard?ID=KFLSANIB27" title="-KFLSANIB27">-KFLSANIB27</a></li>\
   <li><a href="http://www.wxforum.net/" title="WXForum">WXforum.net</a></li>\
   <li><a href="http://www.findu.com/cgi-bin/wxpage.cgi?call=FW8511" title="FW8511">APRS-FW8511</a></li>\
   <li><a href="https://www.pwsweather.com/station/pws/sancapweather" title="PWS-SANCAPWEATHER">PWS-SanCap</a></li>\
   <li><a href="wxtides.php" title="Captive/Sound Tides">Tides</a></li>\
   <li><a href="wxweatherlink.php" title="WeatherLink">WeatherLink</a></li>\
</ul>\
' menubar.php

echo "Customize flyout-menu.xml"
sed -i '/Nearby METAR Reports/a\
                <item caption="Steel Guages" link="wxssgauges.php"/>\
                <item caption="WeatherLink" link="wxweatherlink.php"/>\
                <item caption="Tides" link="wxtides.php"/>\
     
' flyout-menu.xml


echo "Customize include-wxstatus.php"
sed -i '/realtimefile/s/15/60/' include-wxstatus.php

echo "Customize noaafct/noaaSettings.php"
sed -i -e '/myLatitude/s/= \x27.*\x27;/= \x2726.468666\x27;/' \
       -e '/myLongitude/s/= \x27.*\x27;/= \x27-82.159859\x27;/'   \
       -e '/myTimezone/s/= \x27.*\x27;/= \x27America\/New_York\x27;/'   \
       -e '/myArea/s/= \x27.*\x27;/= \x27Sanibel\x27;/'   \
       -e '/myStation/s/= \x27.*\x27;/= \x27SanCapWeather.com\x27;/'   noaafct/noaaSettings.php

echo "Customize noaafct/noaaDigitalGenerateHtml.php"
sed -i '/<?php/a\
error_reporting(0);
' noaafct/noaaDigitalGenerateHtml.php

echo "Customize davconvp2CW.php"
sed -i '/graphurl/s/davcon24.txt/mount\/saratoga\/davcon24.txt/'  davconvp2CW.php
# WeeWX writes WD-style clientraw.txt/clientrawextra.txt, so run davcon in WD mode
grep -q "WXsoftware == 'WEEWX'" davconvp2CW.php || \
  sed -i -e "/if (isset(\$SITE\[.WXsoftware.\])) {\$WXsoftware = \$SITE\[.WXsoftware.\];}/a\\      if (\$WXsoftware == \x27WEEWX\x27) {\$WXsoftware = \x27WD\x27;}  // WeeWX writes WD-style clientraw files\n      if (!isset(\$vpforecasttext)) {\$vpforecasttext = \x27\x27;}  // not provided by WEEWXtags.php" \
         -e "s|^\$graphurl = \x27./clientrawextra.txt\x27;|\$graphurl = \x27./mount/clientrawextra.txt\x27;|" davconvp2CW.php
# clientraw.txt is always metric; have davcon convert to US units (F, mph, inHg, in)
sed -i "s/^\$uomsys     = 'M';/\$uomsys     = 'I';/" davconvp2CW.php
# Vantage Vue has no UV or Solar sensors: leave $vp2Plus = 'N' (the default)
# Station is a Vantage Vue: use the Vue console layout (davconvueCW-inc.php)
sed -i "s/^\$console    = 'VP2';/\$console    = 'VUE';/" davconvp2CW.php
sed -i 's/caption="VP2 Console"/caption="Vue Console"/' flyout-menu.xml

echo "Customize Steel Gauges"
sed -i '/Combined/,$s/scripts/.\/ssg\/scripts/' ssg/gauges-ss-basic-inc.php
# WeeWX: gauge-data.txt from the weewx-realtime_gauge-data extension, written to the share root.
# No Cumulus-style trend images with WeeWX, so turn off the pop-up graphs.
# Vantage Vue has no UV or Solar sensors, so turn those gauges off.
sed -i -e '/showUvGauge/s/true/false/' \
	-e '/showSolarGauge/s/true/false/' \
	-e '/^\s*weatherProgram\s*:/s/: [0-9]*,/: 6,/' \
	-e '/realTimeUrlWeewx/s/\x27gauge-data.txt\x27/\x27.\/mount\/gauge-data.txt\x27/' \
	-e '/^\s*showPopupGraphs\s*:/s/true/false/' ssg/scripts/gauges.js
# gauge-data.txt is currently generated every 5 min report cycle, not realtime.
# Poll every 60s and allow 10 min without new data before showing the station offline.
# When WeeWX moves to realtime gauge-data, delete these two lines to get the defaults (15s / 3 min).
sed -i -e '/^\s*realtimeInterval\s*:/s/: [0-9]*,/: 60,/' \
	-e '/^\s*stationTimeout\s*:/s/: [0-9]*,/: 10,/' ssg/scripts/gauges.js


echo "rename wxindex.php to index.php"
mv wxindex.php index.php
sed -i  -e '/wxindex/s/wxindex/index/' flyout-menu.xml

echo "New Radar view in Settings.php"
sed -i -e '/NWSregion/s/sw/se/' Settings.php

echo "PHP 8.x compatibility fixes"

# Fix: noaacommontemperature() receives e.g. '54F' (string+unit suffix) -- round() is a TypeError in PHP 8.
# The end-of-line anchor avoids a false match on the same variable in an inline else clause.
# Guard: grep skips the sed if upstream has already added a (float) cast.
grep -q '(float)\$value' noaafct/noaaSettings.php || \
    sed -i 's/\(\$color[[:space:]]*= \x27red\x27;[[:space:]]*\)$/\1\n\t\$value\t\t\t= (float)\$value;/' \
        noaafct/noaaSettings.php

# Fix: wsnoaafcttransstr() passes $trans (never initialized, so null) to str_replace() -- deprecated in PHP 8.1.
# Guard: grep skips if upstream has already added the null-coalescing operator.
grep -q '\$trans ?? ' noaafct/noaaSettings.php || \
    sed -i 's/str_replace (\$trans,\x27\x27,/str_replace (\$trans ?? \x27\x27,\x27\x27,/' \
        noaafct/noaaSettings.php

# Fix: liquidNU stores '-' as a missing-data sentinel; string * float is a TypeError in PHP 8.
# Guard: grep skips if upstream has already added a (float) cast.
grep -q '(float)\$arr\[' noaafct/noaaDigitalGenerateHtml.php || \
    sed -i "s/(1\.0 \* \$arr\['liquidNU'\]) > 0/((float)\$arr['liquidNU']) > 0/" \
        noaafct/noaaDigitalGenerateHtml.php

  # Fix: tempAppNU stores '-' as a missing-data sentinel; string * float is a TypeError in PHP 8.
  grep -q '(float)\$arr\[.tempAppNU' noaafct/noaaDigitalGenerateHtml.php || \
      sed -i "s/1\.0\*\$arr\['tempAppNU'\]/(float)\$arr['tempAppNU']/" \
          noaafct/noaaDigitalGenerateHtml.php

  # Fix: defailtIcon can be a non-numeric string; string * float is a TypeError in PHP 8.
  grep -q '(float)\$arrFcst\[.defailtIcon' noaafct/noaaDigitalGenerateHtml.php || \
      sed -i "s/1\.0\*\$arrFcst\['defailtIcon'\]/(float)\$arrFcst['defailtIcon']/" \
          noaafct/noaaDigitalGenerateHtml.php

# Fix: windGustNU stores '-' as missing-data sentinel; 1.0*$gust is a TypeError in PHP 8.
grep -q '(float)\$gust > 0' noaafct/noaaDigitalGenerateHtml.php || \
    sed -i 's/1\.0\*\$gust > 0/(float)\$gust > 0/' \
        noaafct/noaaDigitalGenerateHtml.php

  # Fix: $graphTempMin/$graphTempMax can be '-' sentinel; floor/ceil reject non-numeric strings in PHP 8.
  grep -q 'floor((float)' noaafct/noaaDigitalGenerateHtml.php || \
      sed -i 's/floor (\$graphTempMin)/floor((float)\$graphTempMin)/' \
          noaafct/noaaDigitalGenerateHtml.php

  grep -q 'ceil((float)' noaafct/noaaDigitalGenerateHtml.php || \
      sed -i "s/ceil \t(\$graphTempMax)/ceil((float)\$graphTempMax)/" \
          noaafct/noaaDigitalGenerateHtml.php

  # Fix: fmod() returns float; PHP 8 requires (int) cast for array index.
  grep -q '(int)fmod' noaafct/noaaSettings.php || \
      sed -i 's/\$windlabel\[ fmod(/\$windlabel[ (int)fmod(/' \
          noaafct/noaaSettings.php

  grep -q '(int)fmod' noaafct/noaaLoadJson.php || \
      sed -i 's/\$windlabel\[ fmod(/\$windlabel[ (int)fmod(/' \
          noaafct/noaaLoadJson.php

  # Fix: NWS API no longer always returns 'updated' key; null passed to strtotime/date deprecated in PHP 8.1.
  grep -q '\$string !== null' noaafct/noaaLoadJson.php || {
      sed -i "s/\$array\['updated'\];/\$array['updated'] ?? null;/" noaafct/noaaLoadJson.php
      sed -i "s/\$time\t\t= strtotime(\$string);/\$time\t\t= \$string !== null ? strtotime(\$string) : false;/" noaafct/noaaLoadJson.php
      sed -i "s/= date('c', strtotime(\$string ) );/= \$string !== null ? date('c', strtotime(\$string)) : '';/" noaafct/noaaLoadJson.php
      sed -i "s/date( \$dateLongFormat, \$time).' '.date(\$timeFormat, \$time)/\$time !== false ? date(\$dateLongFormat, \$time).' '.date(\$timeFormat, \$time) : ''/" noaafct/noaaLoadJson.php
  }

# Fix: WEEWXtags.php sets $humidity (and possibly $temperature) to '--' when WeeWX has no reading;
# WEEWX_CBI() then does string * float, a fatal TypeError in PHP 8 that takes down every page.
# Guard: grep skips if the is_numeric() check is already present.
grep -q 'is_numeric(\$inHumidity)' WEEWX-defs.php || \
    sed -i 's/^\(function WEEWX_CBI(\$inTemp,\$inTempUOM,\$inHumidity) {\)/\1\n\tif(!is_numeric($inTemp) or !is_numeric($inHumidity)) { return array(\x27--\x27,\x27\x27,\x27\x27); }/' \
        WEEWX-defs.php

# Fix: same '--' values reach the gizmo's "since last hour" math ($Tnow-$TLast) for humidity/dew point/baro.
# Guard: grep skips if the is_numeric() check is already present.
grep -q 'is_numeric(\$Tnow)' ajax-gizmo.php || \
    sed -i 's/echo gizmo_gen_difference(\$Tnow, \$Tnow-\$TLast,/if(is_numeric($Tnow) and is_numeric($TLast)) &/' \
        ajax-gizmo.php

# Fix: Vantage Vue has no UV sensor, so WEEWXtags.php never defines $VPuv; the gizmo echoes it
# unconditionally (undefined-variable warning) and passes null to strpos() (deprecated in PHP 8.1+).
# Guard: grep skips if the null-coalescing default is already present.
grep -q '\$VPuv ?? ' ajax-gizmo.php || \
    sed -i -e 's/echo \$VPuv;/echo $VPuv ?? \x27--\x27;/' \
           -e 's/gizmo_get_UVrange(\$VPuv)/gizmo_get_UVrange($VPuv ?? \x27--\x27)/' \
        ajax-gizmo.php




#echo "Fix PHP 8.1 deprecation in CU-defs.php"
#sed -i '/windlabel\[ fmod/s/fmod(/(int)fmod(/' CU-defs.php


echo "Fix PHP 8 errors in WEEWX-defs.php (non-numeric '--' values, \${var} deprecation)"
grep -q 'is_numeric(\$rawwind)' WEEWX-defs.php || \
  sed -i "s/^\(\s*\)\$WINDkts = 0.0;/\1\$WINDkts = 0.0;\n\1if(!is_numeric(\$rawwind)) { \$rawwind = 0.0; }/" WEEWX-defs.php
grep -q 'is_numeric(\$WC)' WEEWX-defs.php || \
  sed -i "/convert F to C if need be/i\\  if(!is_numeric(\$WC)) { \$WC = \$TC; }\n  if(!is_numeric(\$HC)) { \$HC = \$TC; }" WEEWX-defs.php
sed -i "s/\\\${\(now_[a-z]*\)}/{\$\1}/g" WEEWX-defs.php
