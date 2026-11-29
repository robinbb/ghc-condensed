module T14186 where

import Data.List (map)
import Data.Function ((.))

foo f g (x, xs) = (f (g x), map (f . g) xs)
bar f g (x, xs) = (f (g x), map (f . g) xs)
