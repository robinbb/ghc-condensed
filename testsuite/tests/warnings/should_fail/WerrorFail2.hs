{-# OPTIONS_GHC -Wall -Werror=missing-signatures #-}

module Werror03 where

import Prelude (fromInteger)

import Data.Int (Int)

-- a shadowing binding: a -Wall warning, still a warning
sInt :: Int -> Int
sInt two = two

-- missing signature: a -Wall warning, fatal under -Werror=missing-signatures
two = 2 :: Int
