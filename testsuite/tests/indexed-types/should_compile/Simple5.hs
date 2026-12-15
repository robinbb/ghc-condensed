{-# LANGUAGE TypeFamilies #-}

module ShouldCompile where

import Data.Char (Char)
import Data.Int (Int)
import Data.String (String)

import Data.Kind (Type)

data family C9 a b :: Type
data instance C9 Int Int = C9IntInt
data instance C9 [_] Int = C9ListInt
data instance C9 [Int] [_]   = C9ListList2

type family D a
type instance D (Int, a) = (Int, a)
type instance D (_, Int) = (Int, Int)

type family E a
type instance E (Char, b) = ([Char], b)
type instance E (_, Int)  = (String, Int)
