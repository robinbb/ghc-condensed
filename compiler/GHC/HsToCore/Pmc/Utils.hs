-- | Utility module for the pattern-match coverage checker.
module GHC.HsToCore.Pmc.Utils (

        tracePm, traceWhenFailPm, mkPmId, patSynViewExpr, patSynViewScrutinee,
        instPatSynCon,
        overlapping, exhaustive, redundantBang,
        isMatchContextPmChecked, isMatchContextPmChecked_SinglePat,
        needToRunPmCheck

    ) where

import GHC.Prelude

import GHC.Types.Basic (Origin(..), requiresPMC)
import GHC.Driver.DynFlags
import GHC.Hs
import GHC.Core.Type
import GHC.Core.DataCon
import GHC.Core.PatSyn ( PatSynView(..), patSynViewFunKey )
import GHC.Core.Multiplicity ( scaledThing )
import GHC.Data.FastString
import GHC.Data.IOEnv
import GHC.Data.Maybe
import GHC.Types.Id
import GHC.Types.Name
import GHC.Types.Unique
import GHC.Types.Unique.Supply
import GHC.Types.Literal ( mkLitIntUnchecked )
import GHC.Core ( CoreExpr, Expr(..), mkApps, collectArgs )
import GHC.Builtin.WiredIn.Prim ( intPrimTy )
import GHC.Types.SrcLoc
import GHC.Utils.Outputable
import GHC.Utils.Misc ( lastMaybe )
import GHC.Utils.Logger
import GHC.HsToCore.Monad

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

-- | The checker's stand-in for a view of a transparent pattern synonym,
-- applied to @y@, with result type @res_ty@: the @i@-th view of the
-- synonym @syn@, or a view through a top-level function. The same view
-- gives the same expression, so the checker's CSE identifies its results
-- on one value. The stand-in's unique comes from the view's key as a
-- string, under a tag of its own, so that no two keys share one.
-- See Note [Transparent pattern synonyms] in GHC.Core.PatSyn
patSynViewExpr :: PatSynView -> Type -> Id -> CoreExpr
patSynViewExpr (PSViewPos syn i) res_ty y =
  mkApps (Var view) [Lit (mkLitIntUnchecked (toInteger i)), Var y]
  where
    key  = newTagUnique (getUnique (patSynViewFunKey syn)) PmViewTag
    view = mkLocalId (mkSystemVarName key (fsLit "view"))
                     ManyTy (mkVisFunTysMany [intPrimTy, idType y] res_ty)
patSynViewExpr (PSViewFun f) res_ty y = App (Var view) (Var y)
  where
    view = mkLocalId (mkSystemVarName (newTagUnique (getUnique f) PmViewFunTag) f)
                     ManyTy (mkVisFunTyMany (idType y) res_ty)

-- | The value a stand-in of 'patSynViewExpr' is applied to, if the
-- expression is such an application.
patSynViewScrutinee :: CoreExpr -> Maybe Id
patSynViewScrutinee e = case collectArgs e of
  (Var view, args)
    | fst (unpkUniqueGrimily (getUnique view))
        `elem` [uniqueTag PmViewTag, uniqueTag PmViewFunTag]
    , Just (Var y) <- lastMaybe args
    -> Just y
  _ -> Nothing

-- | Instantiate a 'GHC.Core.PatSyn.PSCon' of a transparent synonym's shape
-- whose universal type arguments are @tys@ under @subst@: clone its
-- existential binders, and return the substitution for the shapes of its
-- fields, the clones, and the constructor's constraints and field types.
instPatSynCon :: Subst -> DataCon -> [Type] -> [TyVar]
              -> DsM (Subst, [TyVar], ThetaType, [Type])
instPatSynCon subst dc tys bs = do
  us <- getUniqueSupplyM
  let (subst', bs') = cloneTyVarBndrs subst bs us
      dc_subst = zipTvSubst (dataConUnivTyVars dc ++ dataConExTyCoVars dc)
                            (substTys subst tys ++ mkTyVarTys bs')
  pure ( subst', bs', substTheta dc_subst (dataConTheta dc)
       , map (substTy dc_subst . scaledThing) (dataConOrigArgTys dc) )

-- | Generate a fresh `Id` of a given type

mkPmId :: Type -> DsM Id
mkPmId ty = getUniqueM >>= \unique ->
  let occname = mkVarOccFS $ fsLit "pm"
  in  return (mkUserLocalOrCoVar occname unique ManyTy ty noSrcSpan)
{-# NOINLINE mkPmId #-} -- We'll CPR deeply, that should be enough

-- | Check whether the redundancy checker should run (redundancy only). It
-- always does, since a redundant clause is an error, except for record
-- updates.
overlapping :: HsMatchContext fn -> Bool
-- See Note [Inaccessible warnings for record updates]
overlapping RecUpd = False
overlapping _      = True

-- | Check whether unnecessary bangs should be warned about
redundantBang :: DynFlags -> Bool
redundantBang dflags = wopt Opt_WarnRedundantBangPatterns dflags

-- | Check whether the exhaustiveness checker should run for a context
-- (exhaustiveness only): a non-exhaustive match is an error in every such
-- context.
exhaustive :: HsMatchContext fn -> Bool
exhaustive FunRhs{}           = True
exhaustive CaseAlt            = True
exhaustive IfAlt              = True
exhaustive (LamAlt _)         = True
exhaustive PatBindRhs         = True
exhaustive PatBindGuards      = True
exhaustive RecUpd             = True
exhaustive LazyPatCtx         = True
exhaustive ThPatSplice        = False
exhaustive PatSynCtx          = False
exhaustive ThPatQuote         = False
-- Don't check incomplete patterns in list comprehensions, pattern guards
-- etc. They are often *supposed* to be incomplete
exhaustive StmtCtxt{}         = False

-- | Check whether any part of pattern match checking is enabled for this
-- 'HsMatchContext' (does not matter whether it is the redundancy check or the
-- exhaustiveness check).
isMatchContextPmChecked :: Origin -> HsMatchContext fn -> Bool
isMatchContextPmChecked origin ctxt
  =  requiresPMC origin
  && (overlapping ctxt || exhaustive ctxt)

-- | Check whether exhaustivity checks are enabled for this 'HsMatchContext',
-- when dealing with a single pattern (using the 'matchSinglePatVar' function).
isMatchContextPmChecked_SinglePat :: Origin -> HsMatchContext fn -> LPat GhcTc -> Bool
isMatchContextPmChecked_SinglePat origin ctxt pat
  | not (needToRunPmCheck origin)
  = False
  | StmtCtxt {} <- ctxt
  -- For @StmtCtxt@, we are interested in propagating pattern-match information
  -- but not in the actual outcome of pattern-match checking, so we skip
  -- if the pattern is "boring" (gives rise to no long-distance information).
  -- (This is done purely for runtime performance.)
  = not (isBoringHsPat pat) -- See Note [Boring patterns] in GHC.Hs.Pat.
  | otherwise
  = overlapping ctxt || exhaustive ctxt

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
