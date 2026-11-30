{-# LANGUAGE ImpredicativeTypes #-}

module T9858b where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Eq (Eq)
import Data.Int (Int)
import Data.Typeable

test = typeRep (Proxy :: Proxy (Eq Int => Int))



