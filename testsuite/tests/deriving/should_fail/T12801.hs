{-# LANGUAGE Haskell2010 #-}
import Prelude  -- prelude-imports: no dump; list the names by hand
data Container
  = Container [Wibble Int]
  deriving (Eq, Show)

data Wibble a
  = Wibble a
  | Wobble
  deriving (Eq, Functor, Show)
