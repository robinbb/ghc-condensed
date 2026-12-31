
module T26823 where

import Prelude hiding (rem)

allocArray :: Int -> IO ()
allocArray _ = do
  let
    !off    = 18
    !size   = 8
    !vecAli = size

    !rem   = off `rem` vecAli
    !start = if rem == 0 then off else off + ( vecAli - rem )

  start `seq` return ()
