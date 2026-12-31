module ShouldSucceed where

import Prelude

f x = case x of
       True -> True
       False -> x
