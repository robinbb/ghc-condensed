module F12 where

import Prelude

f12 = let f g x = g x
          h = (+)
      in f h 4 5
