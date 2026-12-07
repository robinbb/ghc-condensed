-- | Utility module for the pattern-match coverage checker.
module GHC.HsToCore.Pmc.Utils (

        tracePm, traceWhenFailPm, mkPmId,
        overlapping, exhaustive, redundantBang,
        exhaustivityCheckType,
        isMatchContextPmChecked, isMatchContextPmChecked_SinglePat,
        needToRunPmCheck

    ) where

import GHC.Prelude

import GHC.Types.Basic (Origin(..), requiresPMC)
import GHC.Driver.DynFlags
import GHC.Hs
import GHC.Core.Type
import GHC.Data.FastString
import GHC.Data.IOEnv
import GHC.Data.Maybe
import GHC.Types.Id
import GHC.Types.Name
import GHC.Types.Unique.Supply
import GHC.Types.SrcLoc
import GHC.Utils.Outputable
import GHC.Utils.Logger
import GHC.HsToCore.Monad
import GHC.HsToCore.Errors.Types (ExhaustivityCheckType(..))

import Control.Monad

tracePm :: String -> SDoc -> DsM ()
tracePm herald doc = do
  logger  <- getLogger
  name_ppr_ctx <- mkNamePprCtxDs
  liftIO $ putDumpFileMaybe' logger name_ppr_ctx
            Opt_D_dump_ec_trace "" FormatText (text herald $$ (nest 2 doc))
{-# INLINE tracePm #-}  -- see Note [INLINE conditional tracing utilities]

traceWhenFailPm :: String -> SDoc -> MaybeT DsM a -> MaybeT DsM a
traceWhenFailPm herald doc act = MaybeT $ do
  mb_a <- runMaybeT act
  when (isNothing mb_a) $ tracePm herald doc
  pure mb_a
{-# INLINE traceWhenFailPm #-}  -- see Note [INLINE conditional tracing utilities]

-- | Generate a fresh `Id` of a given type
mkPmId :: Type -> DsM Id
mkPmId ty = getUniqueM >>= \unique ->
  let occname = mkVarOccFS $ fsLit "pm"
  in  return (mkUserLocalOrCoVar occname unique ManyTy ty noSrcSpan)
{-# NOINLINE mkPmId #-} -- We'll CPR deeply, that should be enough

-- | Check whether the redundancy checker should run (redundancy only). It
-- always does, since a redundant clause is an error with no flag (it was
-- the -Woverlapping-patterns warning), except for record updates.
overlapping :: HsMatchContext fn -> Bool
-- See Note [Inaccessible warnings for record updates]
overlapping RecUpd = False
overlapping _      = True

-- | Check whether the exhaustiveness checker should run (exhaustiveness
-- only). It always does where a non-exhaustive match is an error.
exhaustive :: DynFlags -> HsMatchContext fn -> Bool
exhaustive dflags ctxt = case exhaustivityCheckType ctxt of
  ExhaustivityError     -> True
  ExhaustivityWarning f -> wopt f dflags
  NoExhaustivityCheck   -> False

-- | Check whether unnecessary bangs should be warned about
redundantBang :: DynFlags -> Bool
redundantBang dflags = wopt Opt_WarnRedundantBangPatterns dflags

-- | Denotes whether an exhaustiveness check is supported for a context
-- and, if so, whether a non-exhaustive match there is an error with no
-- flag (it was the -Wincomplete-patterns warning) or a warning under a
-- flag.
exhaustivityCheckType :: HsMatchContext fn -> ExhaustivityCheckType
exhaustivityCheckType FunRhs{}           = ExhaustivityError
exhaustivityCheckType CaseAlt            = ExhaustivityError
exhaustivityCheckType IfAlt              = ExhaustivityError
exhaustivityCheckType (LamAlt LamSingle) = uni_patterns
exhaustivityCheckType (LamAlt _case)     = ExhaustivityError
exhaustivityCheckType PatBindRhs         = uni_patterns
exhaustivityCheckType PatBindGuards      = ExhaustivityError
exhaustivityCheckType RecUpd             = ExhaustivityWarning Opt_WarnIncompletePatternsRecUpd
exhaustivityCheckType LazyPatCtx         = uni_patterns
exhaustivityCheckType ThPatSplice        = NoExhaustivityCheck
exhaustivityCheckType PatSynCtx          = NoExhaustivityCheck
exhaustivityCheckType ThPatQuote         = NoExhaustivityCheck
-- Don't check incomplete patterns in list comprehensions, pattern guards
-- etc. They are often *supposed* to be incomplete
exhaustivityCheckType StmtCtxt{}         = NoExhaustivityCheck

uni_patterns :: ExhaustivityCheckType
uni_patterns = ExhaustivityWarning Opt_WarnIncompleteUniPatterns

-- | Check whether any part of pattern match checking is enabled for this
-- 'HsMatchContext' (does not matter whether it is the redundancy check or the
-- exhaustiveness check).
isMatchContextPmChecked :: DynFlags -> Origin -> HsMatchContext fn -> Bool
isMatchContextPmChecked dflags origin ctxt
  =  requiresPMC origin
  && (overlapping ctxt || exhaustive dflags ctxt)

-- | Check whether exhaustivity checks are enabled for this 'HsMatchContext',
-- when dealing with a single pattern (using the 'matchSinglePatVar' function).
isMatchContextPmChecked_SinglePat :: DynFlags -> Origin -> HsMatchContext fn -> LPat GhcTc -> Bool
isMatchContextPmChecked_SinglePat dflags origin ctxt pat
  | not (needToRunPmCheck origin)
  = False
  | StmtCtxt {} <- ctxt
  -- For @StmtCtxt@, we are interested in propagating pattern-match information
  -- but not in the actual outcome of pattern-match checking, so we skip
  -- if the pattern is "boring" (gives rise to no long-distance information).
  -- (This is done purely for runtime performance.)
  = not (isBoringHsPat pat) -- See Note [Boring patterns] in GHC.Hs.Pat.
  | otherwise
  = overlapping ctxt || exhaustive dflags ctxt

-- | Return True when the pattern match checker must run: for every origin
-- that requires it, since the redundancy check is always on.
needToRunPmCheck :: Origin -> Bool
needToRunPmCheck = requiresPMC

{- Note [Inaccessible warnings for record updates]
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
Consider (#12957):

  data T a where
    T1 :: { x :: Int } -> T Bool
    T2 :: { x :: Int } -> T a
    T3 :: T a

  f :: T Char -> T a
  f r = r { x = 3 }

In GHC.Tc.Gen.Expr.desugarRecordUpd, we will conservatively generate a case
for T1 even though it's impossible:

  f r = case r of
          T1 x -> T1 3   -- Inaccessible branch
          T2 x -> T2 3
          _    -> error "Missing"

We don't want to warn about the inaccessible branch because the programmer
didn't put it there!  So we filter out the warning here.
The test case T12957a checks this.

The same can happen for long distance term constraints instead of type
constraints (#17783):

  data T = A { x :: Int } | B
  f r@A{} = r { x = 3 }
  f _     = B

Here, the long distance info from the FunRhs match (@r ~ A x@) will make the
clause matching on @B@ of the desugaring to @case@ redundant. It's generated
code that we don't want to warn about.
-}
