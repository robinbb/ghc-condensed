-- | Whether a child process inherits the descriptors of files opened here, as
-- the child itself sees it. The first line shows that the probe can see an
-- inherited descriptor at all.
module Main (main) where

import Prelude

import Control.Exception (bracket)
import Control.Monad (unless)
import GHC.IO.FD (fdFD)
import GHC.IO.Handle.FD (handleToFd)
import System.Exit (exitFailure)
import qualified System.File.OsPath.Internal as OSP
import System.IO (Handle, IOMode(ReadMode, WriteMode), hClose, hPutStr, stdin)
import System.IO.Temp (withSystemTempDirectory)
import System.OsPath ((</>), encodeFS)
import System.Posix.IO (FdOption(CloseOnExec), setFdOption)
import System.Process (readProcess, system)

-- | What a child says about this handle's descriptor.
probe :: Handle -> IO String
probe h = do
  fd <- fdFD <$> handleToFd h
  readProcess "sh" ["-c", "test -e /dev/fd/" ++ show fd ++ " && echo inherited || echo closed"] ""

main :: IO ()
main = withSystemTempDirectory "file-io" $ \dir' -> do
  dir <- encodeFS dir'
  file <- (dir </>) <$> encodeFS "file"
  template <- encodeFS "temp.txt"
  bracket (OSP.openFile file WriteMode) hClose (`hPutStr` "contents")

  let with open = bracket open hClose
      check what expected actual = do
        putStrLn (what ++ ": " ++ show actual)
        pure (actual == expected)
  results <- sequence
    [ with (OSP.openFile file ReadMode) (\h -> do
        fd <- fdFD <$> handleToFd h
        setFdOption (fromIntegral fd) CloseOnExec False
        probe h) >>= check "flag cleared by hand" "inherited\n"
    , with (OSP.openFile file ReadMode) probe >>= check "openFile" "closed\n"
    , with (OSP.openExistingFile file ReadMode) probe >>= check "openExistingFile" "closed\n"
    , OSP.withFile file ReadMode probe >>= check "withFile" "closed\n"
    , with (snd <$> OSP.openTempFile dir template) probe >>= check "openTempFile" "closed\n"
      -- the file becomes descriptor 0, the child's standard input
    , do hClose stdin
         with (OSP.openFile file ReadMode) (\h -> do
           fd <- fdFD <$> handleToFd h
           code <- system "test \"$(cat)\" = contents"
           pure (show fd ++ ": " ++ show code)) >>= check "openFile after hClose stdin" "0: ExitSuccess"
    ]
  unless (and results) exitFailure
