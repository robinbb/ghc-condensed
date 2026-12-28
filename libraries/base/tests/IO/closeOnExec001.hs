-- Which descriptors does a program inherit when it starts while a Handle is
-- open? See Note [Close-on-exec] in HsBase.h. Each line shows what a child
-- process sees, not the flag. The first shows that the probe can see an
-- inherited descriptor at all.
module Main (main) where

import Prelude

import Control.Exception (bracket)
import GHC.IO.FD (fdFD)
import GHC.IO.Handle (hDuplicate, hDuplicateTo)
import GHC.IO.Handle.FD (handleToFd)
import System.Directory (removeFile)
import System.IO
import System.Posix.IO (FdOption(CloseOnExec), setFdOption)
import System.Process

-- | Whether a child has this handle's descriptor open.
probe :: String -> Handle -> IO ()
probe what h = do
  fd <- fdFD <$> handleToFd h
  r <- readProcess "sh" ["-c", "test -e /dev/fd/" ++ show fd ++ " && echo inherited || echo closed"] ""
  hPutStr stderr (what ++ ": " ++ r)

main :: IO ()
main = do
  writeFile file "contents of the file\n"

  withFile file ReadMode $ \h -> do
    fd <- fdFD <$> handleToFd h
    setFdOption (fromIntegral fd) CloseOnExec False
    probe "flag cleared by hand" h

  withFile file ReadMode $ probe "openFile, ReadMode"
  withFile file AppendMode $ probe "openFile, AppendMode"
  withBinaryFile file ReadMode $ probe "openBinaryFile"
  bracket (openTempFile "." "closeOnExec001.tmp")
          (\(path, h) -> hClose h >> removeFile path)
          (probe "openTempFile" . snd)
  withFile file ReadMode $ \h ->
    bracket (hDuplicate h) hClose $ probe "hDuplicate"
  withFile file ReadMode $ \h ->
    withFile file ReadMode $ \h' -> do
      hDuplicateTo h h'
      probe "hDuplicateTo" h'

  -- The standard streams stay inheritable, whichever call fills them.
  hClose stdin
  withFile file ReadMode $ \h -> do
    fd <- fdFD <$> handleToFd h
    hPutStrLn stderr ("openFile after hClose stdin: descriptor " ++ show fd)
    callProcess "sh" ["-c", "cat >&2"]
  withFile file ReadMode $ \h -> do   -- descriptor 0 again
    withFile out WriteMode $ \o -> do
      hDuplicateTo o stdout
      callProcess "echo" ["written by a child to the new stdout"]
    hGetLine h >>= hPutStrLn stderr . ("descriptor 0 read by its owner: " ++)
  readFile out >>= hPutStr stderr
  where
    file = "closeOnExec001.in"
    out  = "closeOnExec001.out"
