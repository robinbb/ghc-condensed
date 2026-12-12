{-# LANGUAGE BangPatterns #-}

module T1087 where

import Prelude (fromInteger)

import Data.Bool (Bool(False))

prefix_1 = let at _ !_ = False in at 1 2
prefix_2 = let (.!.) _ !_ = False in 1 .!. 2

infix_tilde_1 = let _ `at` ~_ = False in at 1 2
infix_tilde_2 = let _ .!. ~_ = False in 1 .!. 2
infix_tilde_3 = let ~_ .!. _ = False in 1 .!. 2

infix_bang_1 = let _ .!. !_ = False in 1 .!. 2
infix_bang_2 = let _ `at` !_ = False in at 1 2
infix_bang_3 = let !_ .!. _ = False in 1 .!. 2
