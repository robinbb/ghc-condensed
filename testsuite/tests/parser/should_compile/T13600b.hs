module T13600b where

import Prelude

import qualified Data.List.NonEmpty as NE

f ! (Just x') = f !! x'
f ! _ = maybe (error "head: empty list") NE.head (NE.nonEmpty f)

x = [1,2,3] ! Just 1
