.. _impredicative-polymorphism:

Impredicative polymorphism
==========================

GHC instantiates a polymorphic function at a polymorphic type (one with
foralls) as readily as at a monomorphic type. For example, ::

    runST :: (forall s. ST s a) -> a
    id :: forall b. b -> b

    foo = id runST   -- Accepted

The definition of ``foo`` instantiates ``id``\'s type with
``b := (forall s. ST s a) -> a``. Instantiating polymorphic type variables
with polymorphic types is called *impredicative polymorphism*.

GHC has robust support for *impredicative polymorphism*, using the
so-called Quick Look inference algorithm. It is described in the paper
`A quick look at impredicativity
<https://www.microsoft.com/en-us/research/publication/a-quick-look-at-impredicativity/>`__
(Serrano et al, ICFP 2020). Earlier versions of GHC switched it on with
the ``ImpredicativeTypes`` extension (unreliably in 6.10 to 9.0, and
through Quick Look from 9.2); GHC no longer has that extension, and
impredicative polymorphism is always available.

Impredicative polymorphism means that

- User-written types may have foralls under type constructors, not just
  under arrows.  For example ``f :: Maybe (forall a. [a] -> [a])`` is a
  legal type signature.

- A Visible Type Application (when :extension:`TypeApplications` is
  enabled) may be a polymorphic type.  For example, you can write
  ``reverse @(forall b. b->b) xs``.  Using VTA with a polymorphic type
  argument is useful in cases when Quick Look cannot infer the correct
  instantiation.

- The Quick Look type inference algorithm, as described in the paper,
  infers impredicative instantiations of polymorphic functions in many
  cases. For example, ``reverse xs`` will typecheck even if
  ``xs :: [forall a. a->a]``, by instantiating ``reverse`` at type
  ``forall a. a->a``.  Likewise ``runST $ do { ... }`` typechecks by
  instantiating ``($)`` impredicatively; GHC no longer needs the special
  typing rule it had for ``($)`` for many years.

Note that the treatment of type-class constraints and implicit parameters
remains entirely monomorphic.  Specifically:

- You cannot apply a type class to a polymorphic type. This is illegal:
  ``f :: C (forall a. a->a) => [a] -> [a]``

- You cannot give an instance declaration with a polymorphic argument.
  This is illegal: ``instance C (forall a. a->a)``

- An implicit parameter cannot have a polymorphic type:
  ``g :: (?x :: forall a. a->a) => [a] -> [a]``
