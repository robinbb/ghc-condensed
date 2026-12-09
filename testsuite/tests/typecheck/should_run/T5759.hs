{-# LANGUAGE UndecidableInstances, FunctionalDependencies #-}

module Main where

import Data.Eq (Eq)
import Text.Show (Show)
import System.IO (print)
import Prelude (Integer, Num(fromInteger, (+), (*), abs, signum, negate))
import Prelude (error)

class Container a b | a -> b where
    make :: b -> a

data Cont a = Cont a deriving (Show, Eq)

instance Container (Cont a) a where
    make x = Cont x

instance {-# OVERLAPPABLE #-} (Container a b, Show a, Eq a, Num b) => Num a where
    fromInteger x = make (fromInteger x)
    (+) = error "+: not implemented"
    (*) = error "*: not implemented"
    abs = error "abs: not implemented"
    signum = error "signum: not implemented"
    negate = error "negate: not implemented"

d = fromInteger 3 :: Cont Integer

main = print d