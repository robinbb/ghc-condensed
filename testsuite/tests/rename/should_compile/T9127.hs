{-# LANGUAGE BangPatterns #-}
module T9127 where

import Prelude (Num((*)))

f = let !_ = 2 * 2
    in 2*2
