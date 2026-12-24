{-# LANGUAGE Trustworthy #-}
{-# LANGUAGE MagicHash, StandaloneDeriving, BangPatterns,
             ConstraintKinds,
              FunctionalDependencies #-}

{-# LANGUAGE AllowAmbiguousTypes, RoleAnnotations #-}
  -- LANGUAGE pragmas: see Note [IP: the class behind HasCallStack]

{-# OPTIONS_HADDOCK not-home #-}
{-# OPTIONS_GHC -fdefines-known-key-names #-}
-----------------------------------------------------------------------------
-- |
-- Module      :  GHC.Internal.Classes.IP
-- Copyright   :  (c) The University of Glasgow, 1992-2002
-- License     :  see libraries/base/LICENSE
--
-- Maintainer  :  ghc-devs@haskell.org
-- Stability   :  internal
-- Portability :  non-portable (GHC extensions)
--
-- Basic classes.
-- Do not import this module directly.  It is an GHC internal only
-- module.  Some of its contents are instead available from @Prelude@
-- and @GHC.Int@.
--
-----------------------------------------------------------------------------

module GHC.Internal.Classes.IP( IP(..) ) where

import GHC.Internal.Types

-- | The class behind 'HasCallStack' (@IP "callStack" CallStack@) and
-- 'HasExceptionContext' (@IP "exceptionContext" ExceptionContext@), the only
-- two instances of it GHC accepts. IP is declared very early, so that
-- libraries can take advantage of the implicit-call-stack feature.
type role IP nominal representational   -- See (IPRoles)
class IP (x :: Symbol) a | x -> a where
  ip :: a

{- Note [IP: the class behind HasCallStack]
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
HasCallStack and HasExceptionContext are synonyms for

   IP "callStack" CallStack
   IP "exceptionContext" ExceptionContext

where ghc-internal:GHC.Internal.Classes.IP is a special class that
GHC knows about, defined in this module. GHC accepts no other constraint
of this class (Note [The two IP constraints] in GHC.Tc.Validity).

* It is a unary type class, with one method `ip`, so it has no cost.
  For example, (IP "callStack" CallStack) is represented just by a
  CallStack. ghc-internal reads the given stack with (ip @"callStack"),
  an occurrence GHC solves from the given without pushing a call site,
  and binds a new one with withDict.

* Criticially, it has a functional dependency:
    class IP (x :: Symbol) a | x -> a where ...
  So if we have
    [G] IP "exceptionContext" ExceptionContext
    [W] IP "exceptionContext" alpha
  the fundep will give us alpha ~ ExceptionContext, as desired.

* The solver has a number of special cases for this class, mainly
  because a binding (withDict @HasCallStack stk body) is like a local
  instance declaration for IP.  Search for uses of `isIPClass`.

Wrinkles

(IPAmbiguity) The single method of IP has an ambiguous type
      ip :: forall a. IP s a => a
   Hence the LANGUAGE pragama AllowAmbiguousTypes.
   The method `ip` is called only in ghc-internal, with a type application.

(IPRoles) IP has a role annotation.  Why?  See #26737.  We want
     [W] IP "callStack" t1 ~R# IP "callStack" t2
  to decompose to give [W] IP t1 ~R# t2, using /representational/
  equality for (t1 ~R# t2) not nominal.

  In general (t1 ~R# t2) does NOT imply (C t1) ~R# (C t2) for any normal
  class, which is why non-nominal roles on a class invite incoherence.
  But it does for IP, because instance selection is controlled by the Symbol,
  not the type of the payload.

  Side note: arguably this treatment could be applied to any class
  with a functional dependency; but for now we restrict it to IP.
-}

