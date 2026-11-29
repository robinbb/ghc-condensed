{-# LANGUAGE ImpredicativeTypes #-}

module T9858b where
import Data.Eq (Eq)
import Data.Int (Int)
import Data.Typeable

test = typeRep (Proxy :: Proxy (Eq Int => Int))



