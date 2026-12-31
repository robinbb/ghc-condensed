module T11541 where

import Prelude

g :: Ord k => k -> v -> ()
g _ _ = ()

f x y =
   let m = min x y
   in  g m foo
