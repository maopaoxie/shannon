function shannon_gui
    fig = uifigure('Name', '香农公式', 'Position', [100 100 1000 600]);

    mainGrid = uigridlayout(fig, [1 2], 'ColumnWidth', {'1x', '2x'}, 'RowHeight', {'1x'});

    % ==================== 左面板 ====================
    leftPanel = uipanel(mainGrid, 'Title', '参数输入');
    leftGrid = uigridlayout(leftPanel, [9, 3], ...
        'RowHeight', {30, 30, 30, 30, 40, 30, 30, 30, 30}, ...
        'Padding', [10 10 10 10]);

    % 第1行：标题
    titleLabel = uilabel(leftGrid, 'Text', '香农公式分析', ...
        'FontSize', 14, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    titleLabel.Layout.Column = [1 3];

    % 第2行：信号功率 S
    uilabel(leftGrid, 'Text', '信号功率 S：', 'HorizontalAlignment', 'right');
    edt_S = uieditfield(leftGrid, 'numeric', 'Value', 2);
    uilabel(leftGrid, 'Text', '');

    % 第3行：噪声功率谱密度 n0
    uilabel(leftGrid, 'Text', '噪声谱密度 n0：', 'HorizontalAlignment', 'right');
    edt_n0 = uieditfield(leftGrid, 'numeric', 'Value', 0.5);
    uilabel(leftGrid, 'Text', '');

    % 第4行：当前带宽 B0
    uilabel(leftGrid, 'Text', '当前带宽 B0：', 'HorizontalAlignment', 'right');
    edt_B0 = uieditfield(leftGrid, 'numeric', 'Value', 50);
    uilabel(leftGrid, 'Text', '');

    % 第5行：三个模式按钮
    uilabel(leftGrid, 'Text', '横轴变量：', 'HorizontalAlignment', 'right');
    buttonGrid = uigridlayout(leftGrid, [1, 3], 'ColumnWidth', {'1x', '1x', '1x'}, 'Padding', [0 0 0 0]);
    buttonGrid.Layout.Column = [2 3];
    btn_S = uibutton(buttonGrid, 'push', 'Text', 'S', 'FontSize', 12);
    btn_N = uibutton(buttonGrid, 'push', 'Text', 'N', 'FontSize', 12);
    btn_B = uibutton(buttonGrid, 'push', 'Text', 'B', 'FontSize', 12);

    % 第6行：手动刷新按钮
    uilabel(leftGrid, 'Text', '');
    btn_calc = uibutton(leftGrid, 'push', 'Text', '手动刷新', 'FontSize', 12);
    btn_calc.Layout.Column = [2 3];

    % 第7行：信道容量显示
    lbl_C = uilabel(fig,'Position',[50 150 300 25],'Text','信道容量 C = ');

    % 第8行：信噪比显示
    lbl_SNR = uilabel(fig,'Position',[50 120 300 25],'Text','信噪比 SNR(dB) = ');

    % 第9行：空行
    uilabel(leftGrid, 'Text', '');
    uilabel(leftGrid, 'Text', '');
    uilabel(leftGrid, 'Text', '');

    % ==================== 右面板 ====================
    rightPanel = uipanel(mainGrid, 'Title', '曲线图');
    rightGrid = uigridlayout(rightPanel, [1 1], 'Padding', [5 5 5 5]);
    ax = uiaxes(rightGrid);
    ax.NextPlot = 'add';
    xlabel(ax, '带宽 B');
    ylabel(ax, '信道容量 C (bps)');
    title(ax, '信道容量随变量变化曲线');
    grid(ax, 'on');

    % ==================== 状态变量 ====================
    mode = 'B';

    % ==================== 绘图函数 ====================
    function updatePlot()
        S = get(edt_S, 'Value');
        n0 = get(edt_n0, 'Value');
        B0 = get(edt_B0, 'Value');

        if n0 <= 0
            errordlg('噪声谱密度必须为正数');
            return;
        end
        if B0 <= 0
            errordlg('当前带宽必须为正数');
            return;
        end

        N = n0 * B0;
        % 使用 log1p 精确计算 log2(1+x) = log1p(x)/log(2)
        C_now = B0 * (log1p(S / N) / log(2));
        snr_dB = 10 * log10(S / N);

        switch mode
            case 'S'
                x_vals = linspace(0, S, 100);
                % C = B0 * log2(1 + x / N)
                C_vals = B0 * (log1p(x_vals / N) / log(2));
                xlabel(ax, '信号功率 S');
                xlim(ax, [0, S]);
                redX = S;
                redY = C_now;

            case 'N'
                x_vals = linspace(0, N, 100);
                % 避免除零，第一个点设为小正数，最后再修正
                x_vals(1) = eps(N);
                C_vals = B0 * (log1p(S ./ x_vals) / log(2));
                C_vals(1) = B0 * (log1p(S / eps(N)) / log(2)); % 接近0时的近似
                xlabel(ax, '噪声功率 N');
                xlim(ax, [0, N]);
                redX = N;
                redY = C_now;

            case 'B'
                x_vals = linspace(0, B0, 100);
                % 处理 B=0 的点
                x_vals(1) = eps(B0);
                % 使用 log1p 精确计算
                C_vals = x_vals .* (log1p(S ./ (n0 * x_vals)) / log(2));
                C_vals(1) = 0;  % B=0 时容量为0
                xlabel(ax, '带宽 B');
                xlim(ax, [0, B0]);
                redX = B0;
                redY = C_now;
        end

        cla(ax);
        plot(ax, x_vals, C_vals, 'b-', 'LineWidth', 2);
        plot(ax, redX, redY, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
        legend(ax, 'C 曲线', '当前点', 'Location', 'best');

        set(lbl_C, 'Text', sprintf('信道容量 C = %.2f bps', C_now));
        set(lbl_SNR, 'Text', sprintf('信噪比 SNR = %.2f dB', snr_dB));
    end

    % ==================== 回调设置 ====================
    set(btn_S, 'ButtonPushedFcn', @(s, e) changeMode('S'));
    set(btn_N, 'ButtonPushedFcn', @(s, e) changeMode('N'));
    set(btn_B, 'ButtonPushedFcn', @(s, e) changeMode('B'));

    function changeMode(newMode)
        mode = newMode;
        updatePlot();
    end

    set(edt_S, 'ValueChangedFcn', @(s, e) updatePlot());
    set(edt_n0, 'ValueChangedFcn', @(s, e) updatePlot());
    set(edt_B0, 'ValueChangedFcn', @(s, e) updatePlot());
    set(btn_calc, 'ButtonPushedFcn', @(s, e) updatePlot());

    updatePlot();




    

   end