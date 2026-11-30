{-# OPTIONS_GHC -Wno-x-partial #-}
module T13600b where

import Prelude (fromInteger)

import Data.List (head, (!!))
import Data.Maybe (Maybe(Just))

f ! (Just x) = f !! x
f ! y = head f

x = [1,2,3] ! Just 1
  where
    f ! (Just x) = f !! x
    f ! y = head f
