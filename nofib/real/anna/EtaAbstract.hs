
-- ==========================================================--
-- === Add parameters to supercombinators which           ===--
-- === otherwise return functions          EtaAbstract.hs ===--
-- ==========================================================--

module EtaAbstract where
import Prelude (fromInteger, maybe)
import Prelude (error)
import Data.List (drop, filter, length, map, null, takeWhile, (++))
import Data.Bool (not, otherwise)
import Data.Function (flip, (.))
import Data.Eq (Eq((==)))
import Data.Ord (Ord((<), (>)))
import Data.Int (Int)
import Text.Show (Show(show))
import Prelude (Num((-)))
import BaseDefs
import Utils
import MyUtils
import qualified Data.List.NonEmpty as NE


-- ==========================================================--
-- Doesn't assume that the tree has been lambda-lifted.
-- It does however assume that all lambda-terms are
-- directly attached to a let-binding.
--
eaEtaAbstract :: AnnExpr Naam TExpr ->
                 AnnExpr Naam TExpr

eaEtaAbstract ae@(_, AVar _)     = ae
eaEtaAbstract ae@(_, ANum _)     = ae
eaEtaAbstract ae@(_, AConstr _)  = ae
eaEtaAbstract (tau, AAp e1 e2)
   = (tau, AAp (eaEtaAbstract e1) (eaEtaAbstract e2))
eaEtaAbstract (tau, ACase sw alts)
   = (tau, ACase (eaEtaAbstract sw)
                 [(n, (ps, eaEtaAbstract rhs)) | (n, (ps, rhs)) <- alts])
eaEtaAbstract (tau, ALam vs e)
   = (tau, ALam vs (eaEtaAbstract e))

eaEtaAbstract (tau, ALet rf defs body)
   = let typeInfo = [eaUncurry ty | (_, (ty, _)) <- defs]
         mergedDefs = map2nd mergeLams defs
         fixedDefs = myZipWith2 fixOne mergedDefs typeInfo
         fixOne sc@(_, (_, ALam vs _)) (argTs, resT)
            | length vs == length argTs  = sc
            | length vs >  length argTs  = panic "eaEtaAbstract"
            | length vs <  length argTs  = eaMain sc argTs resT
         fixOne sc@(n, (tau', non_lam_b)) (argTs, resT)
            | null argTs  = sc
            | otherwise   = eaMain (n, (tau', ALam [] (tau', non_lam_b))) argTs resT
         mergeLams (tau'', ALam vs (_, ALam vs2 e))
            = mergeLams (tau'', ALam (vs++vs2) e)
         mergeLams anyThingElse = anyThingElse
     in (tau, ALet rf fixedDefs (eaEtaAbstract body))


-- ==========================================================--
--
eaMain :: (Naam, AnnExpr Naam TExpr) ->
          [TExpr] ->
          TExpr ->
          (Naam, AnnExpr Naam TExpr)

eaMain (scname, (tau, ALam vs (tau2, rhs))) argTs resT
   = let actualArity  = length vs
         reqdArity    = length argTs
         newArgsReqd  = reqdArity - actualArity
         newArgs      = eaMakeNewArgs newArgsReqd vs
         newArgsTypes = myZip2 newArgs (drop actualArity argTs)
         appArgTLists = map ((flip drop) argTs)
                            (actualArity `myIntsFromTo` (reqdArity-1))
         appTypes     = map (eaCurry resT) appArgTLists
         newBody      = eaMakeApChain (myZip2 newArgsTypes appTypes) (tau2, rhs)
     in (scname, (tau, ALam (vs++newArgs) newBody))
eaMain _ _ _ = error "eaMain: unexpected arguments"


-- ==========================================================--
--
eaMakeApChain :: [((Naam, TExpr), TExpr)] ->
                 AnnExpr Naam TExpr ->
                 AnnExpr Naam TExpr

eaMakeApChain [] app = app
eaMakeApChain (((v, vtype), vaptype):rest) app
   = eaMakeApChain rest (vaptype, AAp app (vtype, AVar v))


-- ==========================================================--
--
eaMakeNewArgs :: Int -> [Naam] -> [Naam]

eaMakeNewArgs n vs
   = let leadingvs = filter (not . null) (map (takeWhile (== 'v')) vs)
         root = maybe (error "last: empty list") NE.last (NE.nonEmpty (sort ("":leadingvs))) ++ "v"
         newNames = map f (1 `myIntsFromTo` n)
         f n' = root ++ show (n' :: Int)
     in newNames


-- ==========================================================--
--
eaCurry :: TExpr -> [TExpr] -> TExpr

eaCurry resT []           = resT
eaCurry resT (argT:argTs) = TArr argT (eaCurry resT argTs)


-- ==========================================================--
--
eaUncurry :: TExpr -> ([TExpr], TExpr)

eaUncurry (TVar tv) = ([], TVar tv)

eaUncurry (TArr t1 t2)
   = let (rest, final) = eaUncurry t2
     in (t1:rest, final)

eaUncurry (TCons tcon targs)
   = ([], TCons tcon targs)


-- ==========================================================--
-- === end                                 EtaAbstract.hs ===--
-- ==========================================================--


