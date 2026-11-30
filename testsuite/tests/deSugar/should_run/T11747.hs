{-# LANGUAGE GADTs, Strict, TypeApplications
             #-}

import Control.Monad ((>>=))
import Prelude (fromInteger)
import Data.Maybe (Maybe)
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import System.IO (IO, print)
import Data.Typeable

zero :: forall x. Typeable x => Maybe x
zero = do
    Refl <- eqT @Int @x
    pure 0

main :: IO ()
main = print (zero @())
