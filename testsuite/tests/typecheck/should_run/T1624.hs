{-# LANGUAGE FunctionalDependencies #-}

module Main where

import Control.Monad ((>>))

import Data.Maybe (Maybe(Just, Nothing))
import System.IO (print)

class Foo a b | a -> b where
    foo :: a -> Maybe b
    foo x = Nothing

    bar :: a -> b

instance Foo (Maybe a) a where
    bar (Just x) = x


main = do { print (foo (Just 'x'))
          ; print (bar (Just 'y')) }
