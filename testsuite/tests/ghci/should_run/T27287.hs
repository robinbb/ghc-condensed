module T27287 where

import Data.List (reverse)
import Data.String (String)

myfun :: String -> String
myfun xs = case reverse xs of
  [] -> "empty"
  xy -> xy
