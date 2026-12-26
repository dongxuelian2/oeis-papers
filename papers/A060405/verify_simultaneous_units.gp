\p 80

certified_bnf(polynomial) = {
  my(field = bnfinit(polynomial, 1));
  if(!bnfcertify(field), error("Could not certify field: ", polynomial));
  field
};

unit_generators(field) = concat(field.fu, [field.tu[2]]);

unit_coordinates(field, unit) = {
  my(coordinates = bnfisunit(field, unit), generators = unit_generators(field));
  if(#coordinates != #generators ||
     prod(i = 1, #generators, Mod(generators[i], field.nf.pol)^coordinates[i]) != unit,
    error("Could not reconstruct unit coordinates"));
  coordinates
};

/* The relative basis is 1, x, ... over the embedded subfield. */
relative_basis_inverse(subfield, generator, extension) = {
  my(d = poldegree(subfield), m = poldegree(extension)/d, t = Mod(x, extension));
  matrix(d*m, d*m, i, j,
    polcoef(lift(generator^((j-1)%d) * t^((j-1)\d)), i-1))^(-1)
};

relative_norm(unit, p, q, to_relative) = {
  my(d = poldegree(p), m = poldegree(q)/d, t = Mod(x, q),
     columns = vector(m, j, to_relative *
      vector(d*m, i, polcoef(lift(Mod(unit, q) * t^(j-1)), i-1))~),
     multiplication = matrix(m, m, i, j,
      Mod(Polrev(vecextract(columns[j], Str(1+(i-1)*d, "..", i*d))~), p)));
  matdet(multiplication)
};

norm_matrix(subfield, generator, extension) = {
  my(p = subfield.nf.pol, q = extension.nf.pol,
     to_relative = relative_basis_inverse(p, generator, q));
  Mat(apply(v -> unit_coordinates(subfield, relative_norm(v, p, q, to_relative)),
    unit_generators(extension)))
};

match_embedding(subfield, intermediate, intermediate_image, target_image) = {
  my(embeddings = nfisincl(subfield, intermediate));
  for(i = 1, #embeddings,
    if(subst(embeddings[i], x, intermediate_image) == target_image,
      return(Mod(embeddings[i], intermediate))));
  error("Could not match a quadratic subfield")
};

check_compatible(norms) = {
  for(i = 1, matsize(norms)[2],
    if(norms[1,i] || norms[3,i] || norms[2,i]%2 || norms[4,i]%2,
      error("The two cross norms do not agree")))
};

residue_norm_matrix(subfield, generator, extension, generators, residue_group) = {
  my(p = subfield.pol, q = extension.pol, inverse = relative_basis_inverse(p, generator, q));
  Mat(apply(v -> ideallog(subfield, relative_norm(v, p, q, inverse), residue_group), generators))
};

verify_dyadic_sign(a, b, f, e, eta, theta, delta, f5, f2) = {
  my(ga = idealstar(a, 4, 2), gb = idealstar(b, 4, 2),
     gf = idealstar(f, 4, 2), ge = idealstar(e, 4, 2),
     generators = apply(v -> nfbasistoalg(e, v), ge.gen),
     norms = matconcat([residue_norm_matrix(a, eta, e, generators, ga);
                        residue_norm_matrix(b, theta, e, generators, gb);
                        residue_norm_matrix(f, delta, e, generators, gf)]),
     moduli = concat(concat(ga.cyc, gb.cyc), gf.cyc)~,
     t = Mod(x,b.pol), s = t^2-2, theta_prime = s/t, beta = 1+s,
     alpha = Mod(x,a.pol)^2/2, z = (1+f5)*(1+f2)/2,
     branches = [[3,3], [3,-3], [-3,1], [-3,-1], [-1,0]],
     state = [2,1,0,1]);
  for(i=1,48,
    state = [state[2], (state[1]+state[2])%16, state[4], (state[3]+2*state[4])%16]);
  if(state != [2,1,0,1], error("Unexpected recurrence state at period 48"));
  for(i = 1, #branches,
    my(n = branches[i][1], square_root = branches[i][2], m = (n-1)/2,
       aa = alpha^m*(2*alpha*Mod(x,a.pol)*square_root-3*alpha^(m+2)),
       bb = (1-t)*(1-theta_prime)*beta^(m+3)*
            (theta_prime^3*square_root-3*beta^(-m-2)),
       jj = z^(m+1)-Mod(x,f.pol));
    forstep(sign = -1, 1, 2,
      my(target = concat(concat(ideallog(a, -aa, ga), ideallog(b, sign*bb, gb)),
                         ideallog(f, jj, gf)));
      if((matsolvemod(norms, moduli, target) != 0) != (sign == -1),
        error("Unexpected local norm membership for ", [n, square_root, sign]))));
  print("All dyadic anchor reductions require the negative sign in L_B.")
};

verify() = {
  my(pa = x^4-2*x^2-4, pb = x^4-4*x^2+2,
     p5 = x^2-5, p2 = x^2-2, pe, eta, theta, k);
  [pe, eta, theta, k] = polcompositum(pa, pb, 1)[1];
  my(delta = eta*theta, pf = minpoly(delta),
     a = certified_bnf(pa), b = certified_bnf(pb), f = certified_bnf(pf),
     e = certified_bnf(pe), q5 = certified_bnf(p5), q2 = certified_bnf(p2));
  if(apply(g -> g.tu[1], [a,b,f,q5,q2]) != [2,2,2,2,2] ||
     apply(g -> #g.fu, [a,b,f,q5,q2]) != [2,3,5,1,1],
    error("Unexpected unit group structure"));
  my(na = norm_matrix(a, eta, e), nb = norm_matrix(b, theta, e),
     nf = norm_matrix(f, delta, e), norms = matconcat([na; nb; nf]),
     torsion = matrix(13, 3, i, j, if(i == [3,7,13][j], 2, 0)),
     generators = matconcat([norms, torsion]));

  my(f5 = match_embedding(p5, pf, delta, eta^2-1),
     f2 = match_embedding(p2, pf, delta, theta^2-2),
     a5 = norm_matrix(q5, Mod(x,pa)^2-1, a),
     b2 = norm_matrix(q2, Mod(x,pb)^2-2, b),
     nf5 = norm_matrix(q5, f5, f), nf2 = norm_matrix(q2, f2, f),
     cross = matconcat([a5, matrix(2,4), -nf5; matrix(2,3), b2, -nf2]));
  check_compatible(cross*generators);

  if(matsnf(generators) != [0,0,4,2,1,1,1,1,1,1,1,1,1],
    error("Unexpected norm cokernel"));
  my(left, right, smith);
  [left, right, smith] = matsnf(generators, 1);
  my(quotient_cross = cross*left^(-1));
  if(abs(matdet(vecextract(quotient_cross, [1,3], [1,2]))) != 1 ||
     vecextract(quotient_cross, [1,3], "3..13") != matrix(2,11),
    error("Unexpected compatibility map on free coordinates"));
  if(vecextract(quotient_cross, [2,4], [3])%2 == matrix(2,1) ||
     vecextract(quotient_cross, [2,4], [4])%2 != matrix(2,1),
    error("Unexpected compatibility map on torsion coordinates"));
  my(signs = vecextract(left, [3,4], [3,7]));
  if(signs[1,1]%2 || signs[1,2]%2 ||
     matdet([signs[1,1]/2, signs[1,2]/2; signs[2,1], signs[2,2]])%2 != 1,
    error("The two independently adjustable signs must generate the quotient"));
  print("Certified compatible unit triples modulo simultaneous norms: C2 x C2.");
  print("The signs in L_A and L_B represent its two generators.");
  verify_dyadic_sign(a.nf, b.nf, f.nf, e.nf, eta, theta, delta, f5, f2)
};

iferr(verify(), err, print(err); quit(1));
quit(0);
