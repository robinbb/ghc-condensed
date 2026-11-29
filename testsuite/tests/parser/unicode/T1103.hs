{-# LANGUAGE UnicodeSyntax #-}
{-
        Three kinds of Unicode tests for our purposes.
-}

module UniTest where

import Data.Function (($))
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

-- Non working Japanese Unicode test.

てすと3 ∷ IO ()
てすと3 = do
        putStrLn $ show 人間虫 where
        人間虫 = "humasect"
