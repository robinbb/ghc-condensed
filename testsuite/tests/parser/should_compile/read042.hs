{-# OPTIONS -XBangPatterns #-}

-- Various bang-pattern and lazy-pattern tests

module ShouldCompile where

import Prelude (fromInteger)

import Control.Monad (Monad(return, (>>=)))
import System.IO (IO)

main1,main2,main3,main4,main5,main6,main7 :: IO ()

main1 = do
    !_ <- return ()
    return ()

main2 = return () >>= \ !_ -> return ()

main3 = do
    (!_) <- return ()
    return ()

main4 = return () >>= \ (!_) -> return ()

main5 = let !_x = 1 in return ()

main6 = do
    ~_ <- return ()
    return ()

main7 = return () >>= \ ~_ -> return ()


