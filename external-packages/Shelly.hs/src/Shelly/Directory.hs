{-# OPTIONS -Wall #-}
module Shelly.Directory where

import Data.List ((++))
import Data.String (String)
import System.IO (IO)
import Prelude (IOError)
import qualified Prelude (Foldable(null))

import System.IO.Error (modifyIOError, ioeSetLocation, ioeGetLocation)

import qualified System.PosixCompat as Posix

createFileLink :: String -> String -> IO ()
createFileLink target link =
  (`ioeAddLocation` "createFileLink") `modifyIOError` do
    Posix.createSymbolicLink target link

getSymbolicLinkTarget :: String -> IO String
getSymbolicLinkTarget path =
  (`ioeAddLocation` "getSymbolicLinkTarget") `modifyIOError` do
    Posix.readSymbolicLink path

ioeAddLocation :: IOError -> String -> IOError
ioeAddLocation e loc = do
  ioeSetLocation e newLoc
  where
    newLoc = loc ++ if Prelude.null oldLoc then "" else ":" ++ oldLoc
    oldLoc = ioeGetLocation e
