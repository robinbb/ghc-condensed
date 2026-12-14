{-# LANGUAGE GeneralizedNewtypeDeriving #-}

-- Tests newtype deriving with
-- a non-type constructor in the representation

module Main where

import Data.Eq ((==))
import Control.Monad ((>>=), (>>))
import Prelude (fromInteger)

import Data.Functor (Functor)
import Control.Monad (Monad(return))
import Control.Applicative (Applicative)
import Data.Eq (Eq)
import Data.Int (Int)
import System.IO (IO, putChar)
import Prelude (Num((-)))

newtype Wrap m a = Wrap { unWrap :: m a }
    deriving (Functor, Applicative, Monad, Eq)

foo :: Int -> Wrap IO a -> Wrap IO ()
foo 0 _ = return ()
foo n a = do { _ <- a; foo (n-1) a }

main = do { unWrap (foo 3 (Wrap (putChar 'x'))); putChar '\n' }
