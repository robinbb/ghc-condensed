{-# OPTIONS -Wall #-}

module T3696 where

import Prelude (fromInteger)

import Data.Int (Int)

class C a where c :: a

instance C Int where c = 37

def = c

use :: Int
use = def
