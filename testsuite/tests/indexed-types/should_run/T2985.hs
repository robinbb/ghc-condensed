{-# LANGUAGE TypeFamilies, UndecidableInstances #-}
{-# OPTIONS_GHC -Wnot #-}

module Main where

import Prelude (fromInteger)

import System.IO (print)
import Prelude (Num((*), (+), (-), abs, signum), type (~), error)

-- See http://article.gmane.org/gmane.comp.lang.haskell.general/16796
-- and #2985

instance (Num a, Num b, a ~ b) => Num (a,b) where
    (x,y) * (u,v) = (x*u-y*v, x*v+y*u)
    (+) = error "+: not implemented"
    (-) = error "-: not implemented"
    abs = error "abs: not implemented"
    signum = error "signum: not implemented"
    fromInteger = error "fromInteger: not implemented"

test1 = (1,1) * (2,2)
main = print test1
