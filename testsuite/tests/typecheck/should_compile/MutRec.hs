{-# LANGUAGE GHC2021 #-}
module MutRec where
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error)


-- Mutual recursion with different
-- names for the same type variable
f t = x
  where
    x :: [a]
    y :: b
    (x,y,z,_r) = ([y,z], z, maybe (error "head: empty list") NE.head (NE.nonEmpty x), t)


