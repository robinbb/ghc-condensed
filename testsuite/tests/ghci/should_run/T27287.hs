module T27287 where

import Prelude

myfun :: String -> String
myfun xs = case reverse xs of
  [] -> "empty"
  xy -> xy
