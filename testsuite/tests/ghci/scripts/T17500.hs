module T17500 where

import Control.Monad ((>>=))

import Data.Bool (Bool)
import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.String (String)
import System.IO (IO, readFile)

import Data.List ( isInfixOf )

isBCOsFile :: String -> IO Bool
isBCOsFile fname = do
    content <- readFile fname
    pure $ "== Proto-BCOs ==" `isInfixOf` content  -- Check title line
