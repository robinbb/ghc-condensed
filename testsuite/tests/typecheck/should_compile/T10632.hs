{-# LANGUAGE ImplicitParams #-}
{-# OPTIONS_GHC -Wredundant-constraints #-}

import Data.Function (($))
import Data.String (String)
import System.IO (IO, putStrLn)
f :: (?file1 :: String) => IO ()
f = putStrLn $ "f2: "

main :: IO ()
main = let ?file1 = "A" in f
