module C where

import A
import B ()

_a = a  -- the script breaks on a through this import
