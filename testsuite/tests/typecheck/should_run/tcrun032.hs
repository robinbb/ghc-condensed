
{-# LANGUAGE UndecidableInstances #-}

-- This tests the recursive-dictionary stuff.

module Main where

import Control.Monad ((>>))

import Data.List ((++))
import Data.Eq (Eq((==)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (print)

data Fix f = In (f (Fix f))

instance Show (f (Fix f)) => Show (Fix f) where
  show (In x) = "In " ++ show x -- No parens, but never mind

instance Eq (f (Fix f)) => Eq (Fix f) where
  (In x) == (In y) = x==y

data L x = Nil | Cons Int x  deriving( Show, Eq )

main = do { print (In Nil);
            print (In Nil == In Nil) }

