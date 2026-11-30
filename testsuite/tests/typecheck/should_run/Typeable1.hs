{-# LANGUAGE GADTs #-}

import Control.Monad (fail, (>>=), (>>))
import Data.Maybe (Maybe)
import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (undefined)
import Type.Reflection
import Data.Kind

data ComposeK (f :: k' -> Type) (g :: k -> k') a = ComposeK (f (g a))

main :: IO ()
main = do
    let x :: ComposeK Maybe Maybe Int
        x = undefined

    App x y <- pure $ typeOf x
    print (x, y)

    App x y <- pure x
    print (x, y)

    App x y <- pure x
    print (x, y)

    App x y <- pure x   -- This makes GHC panic
    print (x, y)
