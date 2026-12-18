
module Converter (rationalToGray, grayToSignIO, signToGray, Gray, startF, startC, loop', z1', rationalToGray') where

import Control.Monad ((>>=), (>>))
import Prelude (fromInteger, negate)
import Prelude (error)

import Data.List (take)
import Data.Bool (otherwise)
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))
import Data.Ord (Ord((<)))
import Data.Int (Int)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)
import Prelude (Integer)

import Stream
import Data.Ratio
import Control.Concurrent
import System.IO.Unsafe


type Gray = [Integer]
type State = (Integer, Integer)


-- Convert a rational number (in (-1,1)) to its Gray representation
rationalToGray :: Rational -> Gray
rationalToGray x
                |x<0            = f (negate' (rationalToStream (-x))) (0,0)
                |otherwise      = f (rationalToStream x) (0,0)


-- Function to implement the two heads Turing machine that convert a
-- signed-digit stream to the corresponding Gray-code representation
f :: Stream -> State -> Stream
f (x:xs) (0,0)
            |x==(-1)    = 0:f xs (0,0)
            |x==0       = c:1:ds
            |x==1       = 1:f xs (1,0)
            where (c, ds) = case f xs (0,1) of { c':ds' -> (c', ds'); _ -> error "f: unexpected value" }

f (x:xs) (0,1)
            |x==(-1)    = 0:f xs (1,0)
            |x==0       = c:0:ds
            |x==1       = 1:f xs (0,0)
            where (c, ds) = case f xs (0,1) of { c':ds' -> (c', ds'); _ -> error "f: unexpected value" }

f (x:xs) (1,0)
            |x==(-1)    = 1:f xs (0,0)
            |x==0       = c:1:ds
            |x==1       = 0:f xs (1,0)
            where (c, ds) = case f xs (1,1) of { c':ds' -> (c', ds'); _ -> error "f: unexpected value" }

f (x:xs) (1,1)
            |x==(-1)    = 1:f xs (1,0)
            |x==0       = c:0:ds
            |x==1       = 0:f xs (0,0)
            where (c, ds) = case f xs (1,1) of { c':ds' -> (c', ds'); _ -> error "f: unexpected value" }
f _ _ = error "f: unexpected arguments"




-- Anotherway to convert from a rational to Gray code representation
-- Behave exactly the same like above
rationalToGray' :: Rational -> Gray
rationalToGray' x
                |x<0            = signToGray (negate' (rationalToStream (-x)))
                |otherwise      = signToGray (rationalToStream x)


-- Function to convert a signed-digit stream to Gray representation
-- Is much shorter than above
signToGray :: Stream -> Stream
signToGray (1:xs)       = 1:f'(signToGray xs)
signToGray ((-1):xs)    = 0:signToGray xs
signToGray (0:xs)       = c:1:(f' ds)
                        where (c, ds) = case signToGray xs of { c':ds' -> (c', ds'); _ -> error "signToGray: unexpected value" }
signToGray _ = error "signToGray: unexpected argument"



-- Convert a Gray-code stream to the corresponding signed-digit representation
-- Make use of threads
grayToSignIO :: Stream -> IO Stream
grayToSignIO (x1:x2:xs) = do
                        c <- threadTesting(x1:x2:xs)
                        if (c==1)
                           then (do  co <- unsafeInterleaveIO (grayToSignIO (f'(x2:xs)))
                                     return (1:co))
                           else if (c==2)
                                   then (do co <- unsafeInterleaveIO (grayToSignIO (x2:xs))
                                            return ((-1):co))
                                   else (do co <- unsafeInterleaveIO (grayToSignIO (x1:f' xs))
                                            return (0:co))
grayToSignIO _ = error "grayToSignIO: unexpected argument"

-- Flip the first bit of an infinite stream
f' (x:xs) = (f'' x):xs
            where f'' 1 = 0
                  f'' 0 = 1
                  f'' _ = error "f'': unexpected argument"
f' _ = error "f': unexpected argument"


-- Launch two threads which run concurrently, test for the first digit of the stream (1, 0 or bottom)
-- As soon as one thread terminate, grab that result and proceed
threadTesting :: Stream -> IO Int
threadTesting xs = do   m <- newEmptyMVar
                        c1 <- forkIO (f1 m xs)
                        c2 <- forkIO (f2 m xs)
                        c <- takeMVar m
                        killThread c1
                        killThread c2
                        return c

-- Test case 1, when the first bit is either 1 or 0.
-- In case of bottom, f1 will never terminate, then f2 will definitely terminate
f1 :: MVar Int -> Stream -> IO()
f1 m (0:_) = putMVar m 2
f1 m (1:_) = putMVar m 1
f1 _ _ = error "f1: unexpected arguments"

-- Test case 2, when the first bit is completely ignored, esp in case it was a bottom
-- If the second bit is 1, then we can output, don't care value of the first bit
-- If the second bit is 0, then loop forever, give chances to f1 to terminate
f2 :: MVar Int -> Stream -> IO()
f2 m (_:c2:_)
                |c2==1          = putMVar m 3
                |otherwise      = yield
f2 _ _ = error "f2: unexpected arguments"




-- Testing
startC :: IO()
startC = do
            c<- unsafeInterleaveIO (grayToSignIO (1:1:z0))
            putStrLn (show (take 100 c))


startF = signToGray ((-1):1:z0)


z0 = 0:z0
loop' = loop'
z1' = (1:z1')
