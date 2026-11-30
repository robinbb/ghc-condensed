{-# OPTIONS_GHC -fplugin=TcPlugin_InitStop_Plugin #-}
{-# OPTIONS_GHC -Wincomplete-patterns #-}

module TcPlugin_InitStop_Ghci where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Int (Int)

f :: Bool -> Int
f True = 1

g :: Bool -> Int
g False = 2
