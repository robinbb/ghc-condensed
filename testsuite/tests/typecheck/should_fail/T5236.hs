{-# LANGUAGE FunctionalDependencies  #-}

module T5236 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool(True))

data A
data B

class Id a b | a -> b, b -> a

instance Id A A
instance Id B B

-- The fundeps mean that this type signature
-- has a (derived) insoluble Given, A~B, but
-- we now ignore that (#12466)
loop :: Id A B => Bool
loop = True

-- f :: Bool
-- f = loop
