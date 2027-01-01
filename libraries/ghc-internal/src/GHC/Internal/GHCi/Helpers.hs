{-# LANGUAGE Trustworthy #-}

-----------------------------------------------------------------------------
-- |
-- Module      :  GHC.Internal.GHCi.Helpers
-- Copyright   :  (c) The GHC Developers
-- License     :  see libraries/base/LICENSE
--
-- Maintainer  :  ghc-devs@haskell.org
-- Stability   :  internal
-- Portability :  non-portable (GHC Extensions)
--
-- Various helpers used by the GHCi shell.
--
-- /The API of this module is unstable and not meant to be consumed by the general public./
-- If you absolutely must depend on it, make sure to use a tight upper
-- bound, e.g., @base < 4.X@ rather than @base < 5@, because the interface can
-- change rapidly without much warning.
--
-----------------------------------------------------------------------------

module GHC.Internal.GHCi.Helpers
  ( disableBuffering, defaultBuffering, flushAll
  , evalWrapper
  , flushScript, scriptWrapper
  ) where

import GHC.Internal.Base
import GHC.Internal.Exception.Type (ExceptionWithContext (..))
import GHC.Internal.Foreign.C.Error (Errno (..), ePIPE)
import GHC.Internal.IO (catchNoPropagate, rethrowIO, throwIO)
import GHC.Internal.IO.Exception
  (ExitCode (..), IOErrorType (..), IOException (..))
import GHC.Internal.IO.Handle
  (BufferMode (..), hFlush, hIsTerminalDevice, hSetBuffering)
import GHC.Internal.IO.StdHandles (stdin, stdout, stderr)
import GHC.Internal.Maybe (Maybe (..))
import qualified GHC.Internal.Stack.Types as Rebindable
import GHC.Internal.System.Environment (withProgName, withArgs)

disableBuffering :: IO ()
disableBuffering = do
  hSetBuffering stdin NoBuffering
  hSetBuffering stdout NoBuffering
  hSetBuffering stderr NoBuffering

-- | Give @stdout@ and @stderr@ the buffering with which a compiled program
-- starts (see "GHC.Internal.IO.StdHandles"). @stdin@ is left alone.
defaultBuffering :: IO ()
defaultBuffering = do
  is_terminal <- hIsTerminalDevice stdout
  hSetBuffering stdout $
    if is_terminal then LineBuffering else BlockBuffering Nothing
  hSetBuffering stderr NoBuffering

flushAll :: IO ()
flushAll = do
  hFlush stdout
  hFlush stderr

evalWrapper :: String -> [String] -> IO a -> IO a
evalWrapper progName args m =
  withProgName progName (withArgs args m)

-- | 'evalWrapper' and 'flushAll' for a script (@ghc -e@, @ghc --run@, @runghc@).
-- See Note [A script whose reader has gone].
scriptWrapper :: String -> [String] -> IO a -> IO a
scriptWrapper progName args m =
  exitIfReaderGone (evalWrapper progName args m)

flushScript :: IO ()
flushScript = exitIfReaderGone flushAll

{- Note [A script whose reader has gone]
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
A compiled program whose stdout is a pipe without a reader ends with exit code 0
and says nothing (real_handler in GHC.Internal.TopHandler), as in `prog | head`.
A script should do the same under `ghc -e`, `ghc --run` and runghc.

GHCi's own handler cannot see to that. An exception of the interpreted code
reaches it as a String (GHCi.Message.SerializableException), and with a static
GHC or an external interpreter the script's stdout is not the one that GHC
knows. So we look at the exception here, in the interpreter, and turn it into
the ExitSuccess that it amounts to, which does reach GHCi as what it is.

Both the script and the flush after it need this: the output may fit in the
buffer, and then it is the flush that fails.

Test: ghc-e/should_run/GhcEBrokenPipe
-}
exitIfReaderGone :: IO a -> IO a
exitIfReaderGone io = io `catchNoPropagate` \e@(ExceptionWithContext _ ioe) ->
  case ioe of
    IOError { ioe_type = ResourceVanished, ioe_errno = Just errno, ioe_handle = Just hdl }
      | Errno errno == ePIPE, hdl == stdout -> throwIO ExitSuccess
    _ -> rethrowIO e
