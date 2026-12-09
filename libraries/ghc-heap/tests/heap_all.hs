-- The simplifier changes the shapes of closures that we expect.
{-# OPTIONS_GHC -O0 #-}
{-# LANGUAGE BangPatterns, MagicHash, UnboxedTuples #-}

import Prelude (fromInteger, fromRational)
import Data.List (all, map, unlines, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Function (id, ($))
import Data.Eq (Eq((==)))
import Data.Enum (Enum(toEnum))
import Text.Show (Show(show))
import System.IO (putStrLn)
import Prelude (Num((+)), error)
import GHC.Exts.Heap

import Control.Concurrent.MVar
import Control.Monad
import GHC.Exts
import GHC.IO
import GHC.IORef
import GHC.MVar
import GHC.Ptr
import GHC.Stack
import GHC.STRef
import GHC.Weak

exData :: (Int,Int)
exData = (1,2)

exItbl :: StgInfoTable
exItbl = StgInfoTable
    { entry = Nothing
    , ptrs = 0
    , nptrs = 0
    , tipe = toEnum 0
    , srtlen = 0
    , code = Nothing
    }

exConstrClosure :: Closure
exConstrClosure = ConstrClosure
    { info = exItbl{tipe=CONSTR_1_0, ptrs=1, nptrs=0}
    , ptrArgs = []
    , dataArgs = []
    , pkg = "base"
    , modl = "GHC.Base"
    , name = "Just"
    }

exFunClosure :: Closure
exFunClosure = FunClosure
    { info = exItbl{tipe=FUN_0_1, ptrs=0, nptrs=1}
    , ptrArgs = []
    , dataArgs = [0]
    }

exThunkClosure :: Closure
exThunkClosure = ThunkClosure
    { info = exItbl{tipe=THUNK}
    , ptrArgs = []
    , dataArgs = []
    }

exSelectClosure :: Closure
exSelectClosure = SelectorClosure
    { info = exItbl
    , selectee = asBox exData
    }

exPAPClosure :: Closure
exPAPClosure = PAPClosure
    { info = exItbl{tipe=PAP}
    , arity = 1
    , n_args = 1
    , fun = asBox id
    , payload = []
    }

exAPClosure :: Closure
exAPClosure = APClosure
    { info = exItbl{tipe=AP}
    , arity = 0
    , n_args = 0
    , fun = asBox id
    , payload = []
    }

exAPStackClosure :: Closure
exAPStackClosure = APStackClosure
    { info = exItbl{tipe=AP_STACK}
    , fun = asBox id
    , payload = []
    }

exIndClosure :: Closure
exIndClosure = IndClosure
    { info = exItbl{tipe=IND}
    , indirectee = asBox []
    }

exBCOClosure :: Closure
exBCOClosure = BCOClosure
    { info = exItbl{tipe=BCO, ptrs=4}
    , instrs = asBox []
    , literals = asBox []
    , bcoptrs = asBox []
    , arity = 0
    , size = 5
    , bitmap = []
    }

exBlackholeClosure :: Closure
exBlackholeClosure = BlackholeClosure
    { info = exItbl{tipe=BLACKHOLE}
    , indirectee = asBox []
    }

exArrWordsClosure :: Closure
exArrWordsClosure = ArrWordsClosure
    { info = exItbl{tipe=ARR_WORDS}
    , bytes = 0
    , arrWords = []
    }

exMutArrClosure :: Closure
exMutArrClosure = MutArrClosure
    { info = exItbl{tipe=MUT_ARR_PTRS_DIRTY}
    , mccPtrs = 0
    , mccSize = 0
    , mccPayload = []
    }

exMVarClosure :: Closure
exMVarClosure = MVarClosure
    { info = exItbl{tipe=MVAR_DIRTY}
    , queueHead = asBox []
    , queueTail = asBox []
    , value = asBox 0
    }

exMutVarClosure :: Closure
exMutVarClosure = MutVarClosure
    { info = exItbl{tipe=MUT_VAR_DIRTY}
    , var = asBox []
    }

exBlockingQClosure :: Closure
exBlockingQClosure = BlockingQueueClosure
    { info = exItbl{tipe=BLOCKING_QUEUE}
    , link = asBox []
    , blackHole = asBox []
    , owner = asBox []
    , queue = asBox []
    }

exWeakClosure :: Closure
exWeakClosure = WeakClosure
    { info = exItbl{tipe=WEAK}
    , cfinalizers = asBox []
    , key = asBox []
    , value = asBox []
    , finalizer = asBox []
    , weakLink = Nothing
    }

exIntClosure :: Closure
exIntClosure = IntClosure
    { ptipe = PInt, intVal = 42 }

exWordClosure :: Closure
exWordClosure = WordClosure
    { ptipe = PWord, wordVal = 42 }

exInt64Closure :: Closure
exInt64Closure = Int64Closure
    { ptipe = PInt64, int64Val = 42 }

exWord64Closure :: Closure
exWord64Closure = Word64Closure
    { ptipe = PWord64, word64Val = 42 }

exAddrClosure :: Closure
exAddrClosure = AddrClosure
    { ptipe = PAddr, addrVal = nullPtr `plusPtr` 42 }

exFloatClosure :: Closure
exFloatClosure = FloatClosure
    { ptipe = PFloat, floatVal = 42.0 }

exDoubleClosure :: Closure
exDoubleClosure = DoubleClosure
    { ptipe = PDouble, doubleVal = 42.0 }

exOtherClosure :: Closure
exOtherClosure = OtherClosure
    { info = exItbl
    , hvalues = []
    , rawWords = []
    }

data A = A (Array# Int)
data MA = MA (MutableArray# RealWorld Int)
data BA = BA ByteArray#
data MBA = MBA (MutableByteArray# RealWorld)
data APC a = APC a

main :: IO ()
main = do

    --------------------------------------------
    -- Objects to inspect

    MA ma <- IO $ \s ->
        case newArray# 0# 0 s of
            (# s1, x #) -> (# s1, MA x #)
    A a <- IO $ \s ->
        case freezeArray# ma 0# 0# s of
            (# s1, x #) -> (# s1, A x #)
    MBA mba <- IO $ \s ->
        case newByteArray# 0# s of
            (# s1, x #) -> (# s1, MBA x #)
    BA ba <- IO $ \s ->
        case newByteArray# 0# s of
            (# s1, x #) ->
                case unsafeFreezeByteArray# x s1 of
                    (# s2, y #) -> (# s2, BA y #)
    bco <- IO $ \s ->
        newBCO# ba ba a 0# ba s
    APC apc <- IO $ \s ->
        case mkApUpd0# bco of
            (# x #) -> (# s, APC x #)

    --------------------------------------------
    -- Closures

    -- Constructor
    let !con = Just (1 :: Int)
    getClosureData con >>=
        assertClosuresEq exConstrClosure

    -- Function
    let !fun = \x -> x + (1 :: Int)
    getClosureData fun >>=
        assertClosuresEq exFunClosure

    -- Thunk
    let thunk = map (+2) [1,2,3 :: Int]
    getClosureData thunk >>=
        assertClosuresEq exThunkClosure

    -- Selector
    -- FAILING: Getting THUNK not THUNK_SELECTOR
    -- let sel = case exData of (a,_) -> a
    -- getClosureData sel >>=
    --     assertClosuresEq exSelectClosure

    -- Partial application
    let !f = map (+ (2 :: Int))
    getClosureData f >>=
        assertClosuresEq exPAPClosure

    -- Applied function
    getClosureData apc >>=
        assertClosuresEq exAPClosure

    -- Suspended thunk evaluation
    -- getClosureData (Just 1) >>=
    --     assertClosuresEq exAPStackClosure

    -- Indirection
    -- getClosureData (Just 1) >>=
    --     assertClosuresEq exIndClosure

    -- ByteCode object
    getClosureData bco >>=
        assertClosuresEq exBCOClosure

    -- Blackhole
    -- getClosureData (Just 1) >>=
    --     assertClosuresEq exBlackholeClosure

    -- Byte array
    getClosureData ba >>=
        assertClosuresEq exArrWordsClosure

    -- Mutable pointer array
    getClosureData ma >>=
        assertClosuresEq exMutArrClosure

    -- MVar
    (MVar v) <- newMVar 1
    getClosureData (unsafeCoerce# v) >>=
        assertClosuresEq exMVarClosure

    -- MutVar
    (IORef (STRef v)) <- newIORef 1
    getClosureData v >>=
        assertClosuresEq exMutVarClosure

    -- Blocking queue
    -- getClosureData (Just 1) >>=
    --    assertClosuresEq exBlockingQClosure

    -- Weak pointer
    Weak wk <- mkWeak (1 :: Int) (1 :: Int) Nothing

    getClosureData wk >>=
        assertClosuresEq exWeakClosure

    -----------------------------------------------------
    -- Unboxed unlifted types

    -- Primitive Int
    let (I# v) = 42
    getClosureData v >>=
        assertClosuresEq exIntClosure

    -- Primitive Word
    let (W# v) = 42
    getClosureData v >>=
        assertClosuresEq exWordClosure

    -- Primitive Int64
    -- FAILING: On 64-bit platforms, v is a regular Int
    -- let (I64# v) = 42
    -- getClosureData v >>=
    --     assertClosuresEq exInt64Closure

    -- Primitive Word64
    -- FAILING: On 64-bit platforms, v is a regular Word
    -- let (W64# v) = 42
    -- getClosureData v >>=
    --     assertClosuresEq exWord64Closure

    -- Primitive Addr
    let (Ptr v) = nullPtr `plusPtr` 42
    getClosureData v >>=
        assertClosuresEq exAddrClosure

    -- Primitive Float
    let (F# v) = 42.0
    getClosureData v >>=
        assertClosuresEq exFloatClosure

    -- Primitive Double
    let (D# v) = 42.0
    getClosureData v >>=
        assertClosuresEq exDoubleClosure

    ------------------------------------------------------
    -- Catch-all type

    -- Other
    -- getClosureData (Just 1) >>=
    --    assertClosuresEq exOtherClosure

    putStrLn "Done. No errors."


-- | Attempt to compare two closures
compareClosures :: Closure -> Closure -> Bool
compareClosures expected actual =
    -- Determine which fields to compare based upon the expected closure
    -- type; a selector of a field that not every constructor has is an
    -- error in this compiler, so the actual closure is matched as well
    case expected of
      ConstrClosure{ info = i1, dataArgs = d1, name = n1 } -> case actual of
        ConstrClosure{ info = i2, dataArgs = d2, name = n2 }
          -> all id [ itblEq i1 i2, d1 == d2, n1 == n2 ]
        _ -> False
      FunClosure{ info = i1, dataArgs = d1 } -> case actual of
        FunClosure{ info = i2, dataArgs = d2 } -> all id [ itblEq i1 i2, d1 == d2 ]
        _ -> False
      ThunkClosure{ info = i1, dataArgs = d1 } -> case actual of
        ThunkClosure{ info = i2, dataArgs = d2 } -> all id [ itblEq i1 i2, d1 == d2 ]
        _ -> False
      SelectorClosure{ info = i1 } -> case actual of
        SelectorClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      PAPClosure{ info = i1, arity = a1, n_args = n1 } -> case actual of
        PAPClosure{ info = i2, arity = a2, n_args = n2 }
          -> all id [ tipeEq i1 i2, a1 == a2, n1 == n2 ]
        _ -> False
      APClosure{ info = i1, arity = a1, n_args = n1 } -> case actual of
        APClosure{ info = i2, arity = a2, n_args = n2 }
          -> all id [ tipeEq i1 i2, a1 == a2, n1 == n2 ]
        _ -> False
      APStackClosure{ info = i1 } -> case actual of
        APStackClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      IndClosure{ info = i1 } -> case actual of
        IndClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      BCOClosure{ info = i1, arity = a1, bitmap = b1 } -> case actual of
        BCOClosure{ info = i2, arity = a2, bitmap = b2 }
          -> all id [ tipeEq i1 i2, a1 == a2, b1 == b2 ]
        _ -> False
      BlackholeClosure{ info = i1 } -> case actual of
        BlackholeClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      ArrWordsClosure{ info = i1, bytes = b1, arrWords = w1 } -> case actual of
        ArrWordsClosure{ info = i2, bytes = b2, arrWords = w2 }
          -> all id [ tipeEq i1 i2, b1 == b2, w1 == w2 ]
        _ -> False
      MutArrClosure{ info = i1, mccPtrs = p1, mccSize = s1 } -> case actual of
        MutArrClosure{ info = i2, mccPtrs = p2, mccSize = s2 }
          -> all id [ tipeEq i1 i2, p1 == p2, s1 == s2 ]
        _ -> False
      MVarClosure{ info = i1 } -> case actual of
        MVarClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      MutVarClosure{ info = i1 } -> case actual of
        MutVarClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      BlockingQueueClosure{ info = i1 } -> case actual of
        BlockingQueueClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      WeakClosure{ info = i1 } -> case actual of
        WeakClosure{ info = i2 } -> tipeEq i1 i2
        _ -> False
      IntClosure{ ptipe = p1, intVal = v1 } -> case actual of
        IntClosure{ ptipe = p2, intVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      WordClosure{ ptipe = p1, wordVal = v1 } -> case actual of
        WordClosure{ ptipe = p2, wordVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      Int64Closure{ ptipe = p1, int64Val = v1 } -> case actual of
        Int64Closure{ ptipe = p2, int64Val = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      Word64Closure{ ptipe = p1, word64Val = v1 } -> case actual of
        Word64Closure{ ptipe = p2, word64Val = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      AddrClosure{ ptipe = p1, addrVal = v1 } -> case actual of
        AddrClosure{ ptipe = p2, addrVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      FloatClosure{ ptipe = p1, floatVal = v1 } -> case actual of
        FloatClosure{ ptipe = p2, floatVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      DoubleClosure{ ptipe = p1, doubleVal = v1 } -> case actual of
        DoubleClosure{ ptipe = p2, doubleVal = v2 } -> all id [ p1 == p2, v1 == v2 ]
        _ -> False
      _ -> error $ "Don't know how to compare expected closure: "
                   ++ show expected
  where
    -- The closure types agree
    tipeEq :: StgInfoTable -> StgInfoTable -> Bool
    tipeEq i1 i2 = tipe i1 == tipe i2

    -- The closure types and layouts agree
    itblEq :: StgInfoTable -> StgInfoTable -> Bool
    itblEq i1 i2 = all id [ tipeEq i1 i2, ptrs i1 == ptrs i2, nptrs i1 == nptrs i2 ]

-- | Assert two closures are equal, checking depending on closure type
assertClosuresEq :: HasCallStack => Closure -> Closure -> IO ()
assertClosuresEq _ c@UnsupportedClosure{} =
    fail $ unlines [ "Unsupported closure returned: " ++ show c
                   , ""
                   , prettyCallStack callStack
                   ]
assertClosuresEq expected actual =
    unless (compareClosures expected actual) $ fail $ unlines
        [ "assertClosuresEq: Closures do not match"
        , "Expected: " ++ show expected
        , "Actual:   " ++ show actual
        , ""
        , prettyCallStack callStack
        ]
