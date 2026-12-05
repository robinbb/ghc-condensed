{-# LANGUAGE TypeFamilyDependencies  #-}

module T6018failclosed2 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

-- this one is a strange beast. Last equation is unreachable, an error here
-- reported before barapp is typechecked; the ambiguity error barapp would
-- draw once the equation is removed stays hidden behind it.
type family Bar a = r | r -> a where
    Bar Int  = Bool
    Bar Bool = Int
    Bar Bool = Char

bar :: Bar a -> Bar a
bar x = x

barapp :: Char
barapp = bar 'c'
