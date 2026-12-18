{-# OPTIONS_GHC -Wall -Werror=missing-signatures #-}

module Werror03 where

import Prelude (fromInteger)

import Data.Int (Int)
import Data.String (String)
import Text.Show (show)

-- a defaulted literal: a -Wall warning, still a warning
s :: String
s = show 2

-- missing signature: a -Wall warning, fatal under -Werror=missing-signatures
two = 2 :: Int
