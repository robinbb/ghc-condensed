{-# LANGUAGE ForeignFunctionInterface #-}

import System.IO (IO, putStrLn)
import Foreign.Ptr
import Control.Monad

data Capability

foreign import ccall unsafe "RtsAPI.h rts_pause"
    unsafe_rts_pause_c :: IO (Ptr Capability)

main :: IO ()
main = do
  -- Making a unsafe call to rts_pause() should fail. We cannot allow this
  -- haskell thread to continue if the RTS is paused.
  _ <- unsafe_rts_pause_c
  putStrLn "Oops! Haskell thread has continued even though RTS was paused."
