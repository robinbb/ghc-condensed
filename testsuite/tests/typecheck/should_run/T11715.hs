{-# LANGUAGE AllowAmbiguousTypes, TypeFamilies, TypeOperators #-}

import Prelude (fromInteger)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (Double, error)
import Data.Kind
import Data.Typeable

unsafeCoerce :: a -> b
unsafeCoerce x = case eqT :: Maybe (Type :~: Constraint) of
                   Nothing -> error "No more bug!"
                   Just r  -> error "Bug!"

main :: IO ()
main = let x :: Int
           x = 42
       in print (unsafeCoerce x :: Double)
