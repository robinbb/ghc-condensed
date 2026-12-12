
{-# LANGUAGE NamedDefaults #-}
module A (
    Stringify(..),
    default Stringify,
    Bingify(..),
    default Bingify
  ) where

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)
import Data.String (String)

class Stringify a where
  stringify :: a -> String

instance Stringify Int where
  stringify _ = "Int"

instance Stringify Bool where
  stringify _ = "Bool"

instance Stringify [Char] where
  stringify _ = "String"

class Bingify a where
  bingify :: a -> String

instance Bingify Int where
  bingify _ = "Int"

instance Bingify Bool where
  bingify _ = "Bool"

instance Bingify [Char] where
  bingify _ = "String"

default Bingify (Int)

-- Switch the order of the defaults, do trigger recomp
default Stringify (Int, Bool)
