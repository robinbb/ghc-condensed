-- Written by Bertram Felgenhauer
--
-- https://gitlab.haskell.org/ghc/ghc/issues/11760#note_131217
--
-- Compile with -threaded -with-rtsopts=-N2

{-# LANGUAGE BangPatterns #-}
import Prelude (fromInteger, maybe, error)
import Data.List (map)
import Data.Function (($), (.))
import Data.Functor ((<$>))
import Data.Eq (Eq((==)))
import Data.Enum (Enum(pred))
import Data.Int (Int)
import System.IO (print)
import Prelude (Num((+), (-)))
import Control.Concurrent
import Control.Monad
import Control.Monad.ST.Lazy
import Control.Exception
import Data.STRef
import Data.IORef
import Data.List (foldl')
import qualified Data.List.NonEmpty as NE

-- evil ST action that tries to synchronize (by busy waiting on the
-- shared STRef) with a concurrent evaluation
evil :: ST s [Int]
evil = do
    r <- strictToLazyST $ newSTRef 0
    replicateM 100 $ do
        i <- strictToLazyST $ readSTRef r
        let !j = i + 1
        strictToLazyST $ writeSTRef r j
        let go 0 = return ()
            go n = do
                i' <- strictToLazyST $ readSTRef r
                when (j == i') $ go (n-1)
        go 100
        return j

main = do
    let res = runST evil
    s0 <- newIORef (map pred (0 : res))
    s1 <- newIORef (map pred (1 : res))
    m0 <- newMVar ()
    m1 <- newMVar ()
    _ <- forkIO $ do
             putMVar m0 ()
             _ <- readIORef s0 >>= evaluate . foldl' (+) 0
             putMVar m0 ()
    _ <- forkIO $ do
             putMVar m1 ()
             _ <- readIORef s1 >>= evaluate . foldl' (+) 0
             putMVar m1 ()
    threadDelay 10000
    replicateM_ 3 $ takeMVar m0 >> takeMVar m1
    v0 <- (maybe (error "tail: empty list") NE.tail . NE.nonEmpty) <$> readIORef s0
    v1 <- (maybe (error "tail: empty list") NE.tail . NE.nonEmpty) <$> readIORef s1
    print (v0 == v1)
