{-# LANGUAGE Haskell2010 #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
import Control.Applicative

newtype Foo a = Foo (a -> a) deriving Applicative
