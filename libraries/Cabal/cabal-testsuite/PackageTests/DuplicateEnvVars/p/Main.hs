module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List.NonEmpty as NE

import Data.List (group, sort)
import System.Environment (getEnvironment)

main = do
    env <- getEnvironment
    let sortedEnv = sort env
        duplicates = filter (\g -> length g > 1) $ group $ map fst sortedEnv

    if null duplicates
        then putStrLn "No duplicate environment variables found."
        else do
            putStrLn "Found duplicate environment variables:"
            mapM_ (\d -> putStrLn $ "  - " ++ (maybe (error "head: empty list") NE.head . NE.nonEmpty) d) duplicates
            fail "Test failed due to duplicate environment variables"
