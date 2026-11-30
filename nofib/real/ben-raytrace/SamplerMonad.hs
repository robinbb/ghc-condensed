{-# LANGUAGE CPP #-}

module SamplerMonad
    ( SamplerM, runSamplerM, liftST
    , Gen, gen
    , oneShotState
    ) where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

#if defined(RNG_LEHMER64_MUT)
import SamplerMonad.STRand
#elif defined(UNBOXED_SAMPLER)
import SamplerMonad.Unboxed
#else
import SamplerMonad.Naive
#endif
