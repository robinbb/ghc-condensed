
#include "HsUnixConfig.h"

module Main (main) where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.List (cycle, filter, length, lines, map, null, splitAt, take,
                  (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right))
import Data.Bool (Bool(False, True), not, otherwise, (&&))
import Data.Function (($), (.))
import Data.Functor (Functor(fmap), (<$>))
import Control.Monad (Monad(return, (>>), (>>=)), MonadFail(fail), (=<<))
import Control.Applicative (Applicative(pure))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord(max, (<=), (>=)))
import Data.String (String)
import Data.Semigroup (Semigroup((<>)))
import Text.Show (Show(show))
import System.IO (IO, print, putStr, putStrLn)
import Prelude (Num((*), (-)), error, fromIntegral)
#if !defined(HAVE_STRUCT_DIRENT_D_TYPE)
main :: IO ()
main = do
    putStrLn "Skipping DirEnt test, since the system doesn't support d_type"
#else

import Control.Exception                (bracket, finally)
import Foreign.C.String                 (peekCString)
import System.Exit
import System.Posix.Directory
import System.Posix.Directory.Internals

peekDirEnt :: DirEnt -> IO (String, DirType)
peekDirEnt dirEnt = do
    dName <- dirEntName dirEnt >>= peekCString
    dType <- dirEntType dirEnt
    return (dName, dType)

testDirTypeOfDot :: DirStream -> IO ()
testDirTypeOfDot dirStream = go where
    go = readDirStreamWith peekDirEnt dirStream >>= \case
        Just (".", DirectoryType) -> do
            putStrLn "Got DirectoryType for . dir"
            exitSuccess
        Just (".", dType) -> die $ "Got " ++ show dType ++ " for . dir!"
        Just _ -> go
        Nothing -> die "Read cwd in Haskell and didn't find . dir!"

main :: IO ()
main = do
    putStrLn "Running Haskell test of dirEntType"
    bracket (openDirStream ".") closeDirStream testDirTypeOfDot
#endif
