{-# LANGUAGE Haskell2010 #-}
module A where
import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.Generics
data A = A deriving (Show, Generic)
data B = B A deriving (Show)
