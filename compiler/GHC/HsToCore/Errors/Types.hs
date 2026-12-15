{-# LANGUAGE TypeFamilies #-}

module GHC.HsToCore.Errors.Types where

import GHC.Prelude

import GHC.Core (CoreRule, CoreExpr, RuleName)
import GHC.Core.DataCon
import GHC.Core.ConLike
import GHC.Core.Type
import GHC.Driver.DynFlags (DynFlags, xopt)
import GHC.Hs
import GHC.HsToCore.Pmc.Solver.Types
import GHC.Types.Error
import GHC.Types.Id
import GHC.Types.InlinePragma (ActivationGhc)
import GHC.Types.Name (Name)
import qualified GHC.LanguageExtensions as LangExt

import GHC.Generics (Generic)

newtype MinBound = MinBound Integer
newtype MaxBound = MaxBound Integer
type MaxUncoveredPatterns = Int
type MaxPmCheckModels = Int

-- | Diagnostics messages emitted during desugaring.
data DsMessage
  -- | Simply wraps a generic 'Diagnostic' message.
  = DsUnknownMessage (UnknownDiagnosticFor DsMessage)

    {-| DsEmptyEnumeration is an error with no flag (it was the
        -Wempty-enumerations warning), reported if an enumeration is empty.

        Example(s):

          main :: IO ()
          main = do
            let enum = [5 .. 3]
            print enum

          Here 'enum' would yield an empty list, because 5 is greater than 3.

        Test case(s):
          warnings/should_compile/T10930
          warnings/should_compile/T18402
          warnings/should_compile/T10930b
          numeric/should_compile/T10929
          numeric/should_compile/T7881
          deSugar/should_run/T18172

    -}
  | DsEmptyEnumeration

    {-| DsIdentitiesFound is an error with no flag (it was the -Widentities
        warning) reported on a use of a Prelude numeric conversion at one type,
        the identity; a RULE left-hand side and a SPECIALISE call are exempt.

        Example(s):

          main :: IO ()
          main = do
            let x = 10
            print $ conv 10

            where
              conv :: Int -> Int
              conv x = fromIntegral x

        Here calling 'conv' is essentially the identity function, and therefore can be omitted.

        Test case(s):
          deSugar/should_compile/T4488
    -}
  | DsIdentitiesFound !Id   -- The conversion function
                      !Type -- The type of conversion

  -- A literal outside the range of its type: an error with no flag (it
  -- was the -Woverflowed-literals warning).
  | DsOverflowedLiterals !Integer
                         !Name
                         !(Maybe (MinBound, MaxBound))
                         !NegLiteralExtEnabled

  -- FIXME(adn) Use a proper type instead of 'SDoc', but unfortunately
  -- 'SrcInfo' gives us an 'SDoc' to begin with.
  | DsRedundantBangPatterns !HsMatchContextRn !SDoc

  -- A clause that earlier clauses make unreachable: an error with no flag
  -- (it was the -Woverlapping-patterns warning).
  -- FIXME(adn) Use a proper type instead of 'SDoc', but unfortunately
  -- 'SrcInfo' gives us an 'SDoc' to begin with.
  | DsOverlappingPatterns !HsMatchContextRn !SDoc

  -- A right-hand side the checker proves inaccessible: an error with no
  -- flag (it was the -Woverlapping-patterns warning too).
  -- FIXME(adn) Use a proper type instead of 'SDoc'
  | DsInaccessibleRhs !HsMatchContextRn !SDoc

  -- The check of a match needed more models than -fmax-pmcheck-models
  -- allows: an error with no flag that stops desugaring (GHC continued
  -- with an unrefined model set and warned).
  | DsMaxPmCheckModelsReached !MaxPmCheckModels

  | DsNonExhaustivePatterns !HsMatchContextRn
                            !MaxUncoveredPatterns
                            [Id]
                            [Nabla]

  | DsTopLevelBindsNotAllowed !BindsType !(HsBindLR GhcTc GhcTc)

    {-| DsUselessSpecialisePragma is a warning (controlled by the -Wuseless-specialisations flag)
        that is emitted for SPECIALISE pragmas that (most likely) don't do anything.

        Examples:

          foo :: forall a. a -> a
          {-# SPECIALISE foo :: Int -> Int #-}
    -}
  | DsUselessSpecialisePragma
      !Name
      !Bool -- ^ is this a @SPECIALISE instance@ pragma?
      !UselessSpecialisePragmaReason

  | DsOrphanRule !CoreRule

  | DsRuleLhsTooComplicated !CoreExpr !CoreExpr

  | DsRuleIgnoredDueToConstructor !DataCon

  | DsRuleBindersNotBound ![Var]
                          -- ^ The list of unbound binders
                          ![Var]
                          -- ^ The original binders
                          !CoreExpr
                          -- ^ The original LHS
                          !CoreExpr
                          -- ^ The optimised LHS

  | DsLazyPatCantBindVarsOfUnliftedType [Var]

  | DsNotYetHandledByTH !ThRejectionReason

  | DsAggregatedViewExpressions [[LHsExpr GhcTc]]

  | DsCannotMixPolyAndUnliftedBindings !(HsBindLR GhcTc GhcTc)

  -- | A body statement of a @do@ block discarding a value of the same
  --   monad, @do { return (return 3); blah }@: an error with no flag
  --   (the former -Wwrong-do-bind warning, hard-coded on).
  | DsWrongDoBind !(LHsExpr GhcTc) !Type

  -- | A body statement of a @do@ block discarding a value of a type
  --   other than @()@: an error with no flag (the former -Wunused-do-bind
  --   warning, hard-coded on).
  | DsUnusedDoBind !(LHsExpr GhcTc) !Type

  | DsRecBindsNotAllowedForUnliftedTys ![LHsBindLR GhcTc GhcTc]

  | DsRuleMightInlineFirst !RuleName !Var !ActivationGhc

  | DsAnotherRuleMightFireFirst !RuleName
                                !RuleName -- the \"bad\" rule
                                !Var

  {-| DsIncompleteRecordSelector is an error (no flag) reported when we are not
      certain whether a record selector application will be successful: the
      selector's data type does not have that field in all its constructors,
      and the pattern-match checker cannot rule those constructors out at the
      application. GHC reported it as a warning under
      -Wincomplete-record-selectors, a flag this compiler lacks.

      Example(s):
      data T = T1 | T2 {x :: Bool}
      f :: T -> Bool
      f a = x a

     Test cases:
       DsIncompleteRecSel1
       DsIncompleteRecSel2
       DsIncompleteRecSel3
  -}
  | DsIncompleteRecordSelector !Name       -- ^ The selector
                               ![ConLike]  -- ^ The partial constructors
                               !Int        -- ^ The max number of constructors reported

  deriving Generic

-- The positional number of the argument for an expression (first, second, third, etc)
newtype DsArgNum = DsArgNum Int

-- | Why TemplateHaskell rejected the splice. Used in the 'DsNotYetHandledByTH'
-- constructor of a 'DsMessage'.
data ThRejectionReason
  = ThAmbiguousRecordUpdates !(HsRecUpdField GhcRn GhcRn)
  | ThAbstractClosedTypeFamily !(LFamilyDecl GhcRn)
  | ThForeignLabel !CLabelString
  | ThForeignExport !(LForeignDecl GhcRn)
  | ThMinimalPragmas
  | ThSCCPragmas
  | ThNoUserInline
  | ThExoticFormOfType !(HsType GhcRn)
  | ThAmbiguousRecordSelectors !(HsExpr GhcRn)
  | ThMonadComprehensionSyntax !(HsExpr GhcRn)
  | ThCostCentres !(HsExpr GhcRn)
  | ThExpressionForm !(HsExpr GhcRn)
  | ThExoticStatement [Stmt GhcRn (LHsExpr GhcRn)]
  | ThExoticLiteral !(HsLit GhcRn)
  | ThExoticPattern !(Pat GhcRn)
  | ThUnsupportedTyLit !(HsLit GhcRn)
  | ThGuardedLambdas !(Match GhcRn (LHsExpr GhcRn))
  | ThNegativeOverloadedPatterns !(Pat GhcRn)
  | ThHaddockDocumentation
  | ThWarningAndDeprecationPragmas [LIdP GhcRn]
  | ThSplicesWithinDeclBrackets
  | ThNonLinearDataCon
  | ThDataConVisibleForall
  | ThUnexpectedModifier [LHsModifier GhcRn]
  | ThUnexpectedModifierExpr [LHsModifierOf (LocatedA (HsExpr GhcRn)) GhcRn]

-- | Why is a @SPECIALISE@ pragmas useless?
data UselessSpecialisePragmaReason
  -- | Useless @SPECIALISE@ pragma for a class method
  = UselessSpecialiseForClassMethodSelector
  -- | Useless @SPECIALISE@ pragma for a function with NOINLINE
  | UselessSpecialiseForNoInlineFunction
  -- | Useless @SPECIALISE@ pragma which generates a specialised function
  -- which is identical to the original function at runtime.
  | UselessSpecialiseNoSpecialisation
  deriving Generic

uselessSpecialisePragmaKeepAnyway :: UselessSpecialisePragmaReason -> Bool
uselessSpecialisePragmaKeepAnyway = \case
  UselessSpecialiseForClassMethodSelector -> False
  UselessSpecialiseForNoInlineFunction    -> False
  UselessSpecialiseNoSpecialisation       -> True
    -- See #25389/T25389 for why we might want to keep this specialisation
    -- around even if it seemingly does nothing.

data NegLiteralExtEnabled
  = YesUsingNegLiterals
  | NotUsingNegLiterals

negLiteralExtEnabled :: DynFlags -> NegLiteralExtEnabled
negLiteralExtEnabled dflags =
 if (xopt LangExt.NegativeLiterals dflags) then YesUsingNegLiterals else NotUsingNegLiterals

data BindsType
  = UnliftedTypeBinds
  | StrictBinds
