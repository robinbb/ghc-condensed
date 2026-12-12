-- !!! this test exposed a bug in the take/putMVar implementation in
-- !!! GHC 5.00.  It involves multiple blocking takes & puts on the
-- !!! same MVar.

import Data.Eq ((==))
import Control.Monad ((>>), (>>=))
import Prelude (fromInteger, maybe)
import Prelude (error)
import Data.List (length, map)
import Data.Bool (Bool(False, True), otherwise)
import Control.Monad (Monad(return), sequence)
import Text.Show (Show(show))
import System.IO (putStrLn)
import Prelude (Num((-)), odd)
import Control.Concurrent
import System.IO.Unsafe
import qualified Data.List.NonEmpty as NE

awk True  True  _     = 1
awk False _     True  = 2
awk _     False False = 3
awk _ _ _ = error "awk: unexpected arguments"

awk'1 True  True  _     = 1
awk'1 _ _ _ = error "awk'1: unexpected arguments"
awk'2 False _     True  = 2
awk'2 _ _ _ = error "awk'2: unexpected arguments"
awk'3 _     False False = 3
awk'3 _ _ _ = error "awk'3: unexpected arguments"

awk' x y z | ppm [a1'1,a1'2,a1'3] (x,y,z) = awk'1 x y z
           | ppm [a2'1,a2'2,a2'3] (x,y,z) = awk'2 x y z
           | ppm [a3'1,a3'2,a3'3] (x,y,z) = awk'3 x y z
           | otherwise                      = 0

a1'1 (True,_,_)  s = s True
a1'1 (_,_,_)     s = s False

a1'2 (_,True,_)  s = s True
a1'2 (_,_,_)     s = s False

a1'3 (_,_,_)     s = s True

a2'1 (False,_,_) s = s True
a2'1 (_,_,_)     s = s False

a2'2 (_,_,_)     s = s True

a2'3 (_,_,True)  s = s True
a2'3 (_,_,_)     s = s False

a3'1 (_,_,_)     s = s True

a3'2 (_,False,_) s = s True
a3'2 (_,_,_)     s = s False

a3'3 (_,_,False) s = s True
a3'3 (_,_,_)     s = s False

ppm fs as = unsafePerformIO (ppm' fs as)

ppm' fs as = do m <- newEmptyMVar
                let s = putMVar m
                hs <- sequence [forkIO (f as s)|f <- fs]
                result <- assess (length fs) m
                sequence (map killThread hs)
                return result
                  where assess 0 _ = return True
                        assess n m = do h <- takeMVar m
                                        if h then (assess (n-1) m)
                                             else return False

main = do sequence [putStrLn (show (awk' x y z))|(x,y,z) <- args]
            where args = [
                          (t,t,t),
                          (t,t,f),
                          (t,f,t),
                          (t,f,f),
                          (f,t,t),
                          (f,t,f),
                          (f,f,t),
                          (f,f,f),
                          (t,t,n)
                          --(f,n,t),
                          --(n,f,f),
                         ]
                  t    = True
                  f    = False
                  n    = odd (maybe (error "last: empty list") NE.last (NE.nonEmpty [1..]))
