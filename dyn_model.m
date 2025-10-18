function dydt = dyn_model(t, y, bi, li, LA, tau, rho_0, alphas, U, Tf0, Tc0, M_f, C_f)
    
    y = num2cell(y); 
    [P, C1, C2, C3, C4, C5, C6, Tc, Tc_in, Tf, T1, T1_in, T2, T2_in, TSG, TSG_in] = deal(y{:});

    tau = num2cell(tau);
    [tau_c, tau_f, tau_0, tau_1, tau_2, tau_SG, tau_IHX1, tau_IHX2, tau_SG2, tau_HL1, tau_CL1, tau_HL2, tau_CL2] = deal(tau{:}); % s

    alphas = num2cell(alphas);
    [alpha_h, alpha_c, alpha_f] = deal(alphas{:});    % 1/°C
    b = sum(bi); 

    dPdt = (rho_0 + alpha_h*U(2) + alpha_f*(Tf - Tf0) + alpha_c*(Tc - Tc0) - b) .* P/LA + li(1)*C1 + li(2)*C2 + li(3)*C3 + li(4)*C4 + li(5)*C5 + li(6)*C6;

    dC1dt = bi(1)*P/LA - li(1)*C1;
    dC2dt = bi(2)*P/LA - li(2)*C2;
    dC3dt = bi(3)*P/LA - li(3)*C3;
    dC4dt = bi(4)*P/LA - li(4)*C4;
    dC5dt = bi(5)*P/LA - li(5)*C5;
    dC6dt = bi(6)*P/LA - li(6)*C6;

    dTcdt = (Tf - Tc)/tau_c - 2*(Tc - Tc_in)/tau_0;
    dTc_indt = ((2*T1 - T1_in) - Tc_in)/tau_CL1;

    dTfdt = P/(M_f*C_f) - (Tf - Tc)/tau_f;

    dT1dt = - (T1 - T2)/tau_IHX1 - 2*(T1 - T1_in)/tau_1;
    dT1_indt = ((2*Tc - Tc_in) - T1_in)/tau_HL1;

    dT2dt = (T1 - T2)/tau_IHX2 - 2*(T2 - T2_in)/tau_2;
    dT2_indt = ((2*TSG - TSG_in) - T2_in)/tau_CL2;

    dTSGdt = - (TSG - U(1))/tau_SG2 - 2*(TSG - TSG_in)/tau_SG;
    dTSG_indt = ((2*T2 - T2_in) - TSG_in)/tau_HL2;

    dydt = [dPdt, dC1dt, dC2dt, dC3dt, dC4dt, dC5dt, dC6dt, dTcdt, dTc_indt, dTfdt, dT1dt, dT1_indt, dT2dt, dT2_indt, dTSGdt, dTSG_indt]';

end
