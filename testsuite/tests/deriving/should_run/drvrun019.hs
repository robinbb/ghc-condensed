{-# LANGUAGE GeneralizedNewtypeDeriving #-}

-- Tests newtype deriving with
-- a non-type constructor in the representation

module Main where

import Prelude

newtype Wrap m a = Wrap { unWrap :: m a }
    deriving (Functor, Applicative, Monad, Eq)

foo :: Int -> Wrap IO a -> Wrap IO ()
foo 0 _ = return ()
foo n a = do { _ <- a; foo (n-1) a }

main = do { unWrap (foo 3 (Wrap (putChar 'x'))); putChar '\n' }
