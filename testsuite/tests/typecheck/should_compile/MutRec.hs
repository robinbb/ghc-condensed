{-# LANGUAGE GHC2021 #-}
{-# OPTIONS_GHC -Wno-x-partial #-}
module MutRec where

import Data.List (head)

-- Mutual recursion with different
-- names for the same type variable
f t = x
  where
    x :: [a]
    y :: b
    (x,y,z,_r) = ([y,z], z, head x, t)


