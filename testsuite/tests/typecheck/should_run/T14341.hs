{-# LANGUAGE TypeApplications #-}

import Control.Monad ((>>))
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import Type.Reflection

main :: IO ()
main = do
    print $ typeRep @((,,))
    print $ typeRep @((,,) Int)
    print $ typeRep @((,,) Int Int Int)
