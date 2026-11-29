module F12 where

import Prelude (Num((+)))

f12 = let f g x = g x
          h = (+)
      in f h 4 5
