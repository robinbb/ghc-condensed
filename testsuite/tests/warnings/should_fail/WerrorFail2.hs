{-# OPTIONS_GHC -Wall -Werror=missing-signatures #-}

module Werror03 where

import Prelude (fromInteger)

import Data.Int (Int)

-- unused argument: a -Wall warning, still a warning
sInt :: Int -> Int
sInt s = 1

-- missing signature: a -Wall warning, fatal under -Werror=missing-signatures
two = 2 :: Int
