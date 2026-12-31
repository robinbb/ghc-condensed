module T13157 where

import Prelude

f g x = (case g x of True  -> not
                     False -> id) `seq` True
