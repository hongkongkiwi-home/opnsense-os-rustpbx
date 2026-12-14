<?php

/*
 * Copyright (C) 2026 hongkongkiwi <andy@hongkongkiwi.com>
 * All rights reserved.
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are met:
 *
 * 1. Redistributions of source code must retain the above copyright notice,
 *    this list of conditions and the following disclaimer.
 *
 * 2. Redistributions in binary form must reproduce the above copyright
 *    notice, this list of conditions and the following disclaimer in the
 *    documentation and/or other materials provided with the distribution.
 *
 * THIS SOFTWARE IS PROVIDED ``AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES,
 * INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY
 * AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
 * AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
 * OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 * SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 * INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 * CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 * ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 * POSSIBILITY OF SUCH DAMAGE.
 */

namespace OPNsense\Rustpbx\Api;

use OPNsense\Base\ApiControllerBase;
use OPNsense\Core\Config;

/**
 * Shared CRUD endpoints for simple array-field grids (extensions,
 * trunks, routes). Subclasses set $modelClass, $modelPath and $nodeKey.
 */
abstract class GridControllerBase extends ApiControllerBase
{
    /**
     * fully qualified model class, e.g. '\OPNsense\Rustpbx\Extensions'
     * @var string
     */
    protected static $modelClass = null;

    /**
     * path of the array field in the model, e.g. 'extensions.extension'
     * @var string
     */
    protected static $modelPath = null;

    /**
     * name of a single grid item, e.g. 'extension'
     * @var string
     */
    protected static $nodeKey = null;

    private $mdl = null;

    protected function getModel()
    {
        if ($this->mdl === null) {
            $this->mdl = new static::$modelClass();
        }
        return $this->mdl;
    }

    public function searchAction()
    {
        $result = array("rows" => array());
        if ($this->request->isGet()) {
            $list = explode('.', static::$modelPath, 2);
            foreach ($this->getModel()->{$list[0]}->{$list[1]}->iterateItems() as $node) {
                $result['rows'][] = array_merge(
                    array('uuid' => $node->getAttributes()['uuid']),
                    $node->getNodes()
                );
            }
        }
        return $result;
    }

    public function getAction($uuid = null)
    {
        $mdl = $this->getModel();
        if ($uuid != null) {
            $node = $mdl->getNodeByReference(static::$modelPath . '.' . $uuid);
            if ($node != null) {
                return array(static::$nodeKey => $node->getNodes());
            }
        } else {
            // return a blank node for the add dialog
            $list = explode('.', static::$modelPath, 2);
            $node = $mdl->{$list[0]}->{$list[1]}->add();
            return array(static::$nodeKey => $node->getNodes());
        }
        return array();
    }

    public function addAction()
    {
        $result = array("result" => "failed");
        if ($this->request->isPost()) {
            $mdl = $this->getModel();
            $list = explode('.', static::$modelPath, 2);
            $node = $mdl->{$list[0]}->{$list[1]}->add();
            $node->setNodes($this->request->getPost(static::$nodeKey));

            // perform validation
            $valMsgs = $mdl->performValidation();
            foreach ($valMsgs as $field => $msg) {
                $fieldnm = str_replace($node->__reference, static::$nodeKey, $msg->getField());
                $result["validations"][$fieldnm] = $msg->getMessage();
            }
            if (empty($result["validations"])) {
                $mdl->serializeToConfig();
                Config::getInstance()->save();
                $result = array(
                    "result" => "saved",
                    "uuid" => $node->getAttributes()['uuid'],
                );
            }
        }
        return $result;
    }

    public function setAction($uuid)
    {
        $result = array("result" => "failed");
        if ($this->request->isPost() && $uuid != null) {
            $mdl = $this->getModel();
            $node = $mdl->getNodeByReference(static::$modelPath . '.' . $uuid);
            if ($node != null) {
                $node->setNodes($this->request->getPost(static::$nodeKey));

                $valMsgs = $mdl->performValidation();
                foreach ($valMsgs as $field => $msg) {
                    $fieldnm = str_replace($node->__reference, static::$nodeKey, $msg->getField());
                    $result["validations"][$fieldnm] = $msg->getMessage();
                }
                if (empty($result["validations"])) {
                    $mdl->serializeToConfig();
                    Config::getInstance()->save();
                    $result["result"] = "saved";
                }
            }
        }
        return $result;
    }

    public function delAction($uuid)
    {
        $result = array("result" => "failed");
        if ($this->request->isPost() && $uuid != null) {
            $mdl = $this->getModel();
            $list = explode('.', static::$modelPath, 2);
            if ($mdl->{$list[0]}->{$list[1]}->del($uuid)) {
                $mdl->serializeToConfig();
                Config::getInstance()->save();
                $result['result'] = 'deleted';
            } else {
                $result['result'] = 'not found';
            }
        }
        return $result;
    }

    public function toggleAction($uuid)
    {
        $result = array("result" => "failed");
        if ($this->request->isPost() && $uuid != null) {
            $node = $this->getModel()->getNodeByReference(static::$modelPath . '.' . $uuid);
            if ($node != null) {
                if ($node->enabled->__toString() == "1") {
                    $result['result'] = "Disabled";
                    $node->enabled = "0";
                } else {
                    $result['result'] = "Enabled";
                    $node->enabled = "1";
                }
                $this->getModel()->serializeToConfig();
                Config::getInstance()->save();
            }
        }
        return $result;
    }
}
