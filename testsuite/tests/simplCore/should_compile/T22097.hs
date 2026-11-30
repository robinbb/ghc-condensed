{-# OPTIONS_GHC -ddump-simpl #-}
{-# LANGUAGE TypeApplications #-}
module T22097 where
import Prelude (fromInteger)
import Data.Function (($))
import Data.Int (Int)
import System.IO (IO, print)
import T22097a ( isEven )

main :: IO ()
main = print $ isEven @Int 10
