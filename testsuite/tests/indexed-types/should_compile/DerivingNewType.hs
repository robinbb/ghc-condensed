{-# LANGUAGE TypeFamilies, GeneralizedNewtypeDeriving #-}

module ShouldCompile where

import Data.Functor (Functor)
import Control.Monad (Monad)
import Data.Eq (Eq)
import Data.Int (Int)
import System.IO (IO)

import Control.Applicative (Applicative)

data family S a

newtype instance S Int = S Int
                       deriving Eq

data family S2 a b

newtype instance S2 Int b = S2 (IO b)
                          deriving (Functor, Applicative, Monad)

