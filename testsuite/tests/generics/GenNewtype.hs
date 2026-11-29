{-# LANGUAGE DeriveGeneric #-}

module Main where

import System.IO (print)

import GHC.Generics

data    X = X   deriving Generic
newtype Y = Y X deriving Generic

main = print [isNewtype (from X), isNewtype (from (Y X))]
